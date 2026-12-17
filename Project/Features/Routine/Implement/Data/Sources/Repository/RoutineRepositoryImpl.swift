import Foundation
import RoutineInterface
import RoutineModel

public struct RoutineRepositoryImpl: RoutineRepository {
    private let mutations = RoutineMutationQueue()
    private let storageDataSource: RoutineStorageDataSource
    private let notificationDataSource: RoutineNotificationDataSource

    public init(
        storageDataSource: RoutineStorageDataSource,
        notificationDataSource: RoutineNotificationDataSource
    ) {
        self.storageDataSource = storageDataSource
        self.notificationDataSource = notificationDataSource
    }

    public func fetchRoutines() throws -> [HydrationRoutine] {
        try (storageDataSource.fetchRoutines() ?? [])
            .sorted(by: sortRoutines(lhs:rhs:))
    }

    public func checkAlarmSchedule(repair: Bool) async throws {
        try await mutations.run {
            let enabled = try enabledRoutines(from: fetchRoutines())
            if !enabled.isEmpty, await notificationDataSource.authorizationStatus() != .authorized {
                throw RoutineError.permissionDenied
            }
            guard try await !notificationDataSource.matchesSchedule(for: enabled) else { return }
            guard repair else { throw RoutineError.verificationFailed }
            try await notificationDataSource.scheduleNotifications(for: enabled)
        }
    }

    public func notificationAuthorizationStatus() async -> RoutineNotificationAuthorizationStatus {
        await notificationDataSource.authorizationStatus()
    }

    public func requestNotificationAuthorization() async throws -> RoutineNotificationAuthorizationStatus {
        try await notificationDataSource.requestAuthorization()
    }

    public func saveRoutine(_ routine: HydrationRoutine) async throws {
        try await mutations.run {
            if routine.isEnabled {
                guard await notificationDataSource.authorizationStatus() == .authorized else {
                    throw RoutineError.permissionDenied
                }
            }

            let current = try fetchRoutines()
            let updated = upsert(routine, in: current).sorted(by: sortRoutines(lhs:rhs:))
            try await commit(updated, replacing: current)
        }
    }

    public func deleteRoutine(id: UUID) async throws {
        try await mutations.run {
            let current = try fetchRoutines()
            try await commit(current.filter { $0.id != id }, replacing: current)
        }
    }

    private func upsert(_ routine: HydrationRoutine, in routines: [HydrationRoutine]) -> [HydrationRoutine] {
        var updatedRoutines = routines

        if let index = updatedRoutines.firstIndex(where: { $0.id == routine.id }) {
            updatedRoutines[index] = routine
        } else {
            updatedRoutines.append(routine)
        }

        return updatedRoutines
    }

    private func sortRoutines(lhs: HydrationRoutine, rhs: HydrationRoutine) -> Bool {
        if lhs.hour != rhs.hour {
            return lhs.hour < rhs.hour
        }

        if lhs.minute != rhs.minute {
            return lhs.minute < rhs.minute
        }

        return lhs.title < rhs.title
    }

    private func commit(_ routines: [HydrationRoutine], replacing previousRoutines: [HydrationRoutine]) async throws {
        do {
            try await notificationDataSource.scheduleNotifications(for: enabledRoutines(from: routines))
            try storageDataSource.saveRoutines(routines)
            guard try storageDataSource.fetchRoutines() == routines else {
                throw RoutineError.storageFailed
            }
        } catch {
            let storageFailure = error as? RoutineStorageError
            let original = error as? RoutineError ?? (storageFailure == nil ? .scheduleFailed : .storageFailed)
            do {
                try await notificationDataSource.scheduleNotifications(for: enabledRoutines(from: previousRoutines))
            } catch {
                throw RoutineError.recoveryFailed(original: original, rollback: error as? RoutineError ?? .scheduleFailed)
            }
            if let storageFailure { throw storageFailure }
            throw original
        }
    }

    private func enabledRoutines(from routines: [HydrationRoutine]) -> [HydrationRoutine] {
        routines.filter(\.isEnabled)
    }
}

// Keep the turn across suspension points, including any rollback, until the write finishes.
private actor RoutineMutationQueue {
    private var isRunning = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func run(_ operation: @Sendable () async throws -> Void) async throws {
        if isRunning {
            await withCheckedContinuation { waiters.append($0) }
        } else {
            isRunning = true
        }

        defer {
            if waiters.isEmpty {
                isRunning = false
            } else {
                waiters.removeFirst().resume()
            }
        }
        try Task.checkCancellation()
        try await operation()
    }
}
