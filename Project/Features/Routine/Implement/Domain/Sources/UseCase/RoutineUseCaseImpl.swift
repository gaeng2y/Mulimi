import Foundation
import RoutineInterface
import RoutineModel

public struct RoutineUseCaseImpl: RoutineUseCase {
    private let repository: RoutineRepository

    public init(repository: RoutineRepository) {
        self.repository = repository
    }

    public func fetchRoutines() throws -> [HydrationRoutine] {
        try repository.fetchRoutines()
    }

    public func checkAlarmSchedule(repair: Bool) async throws {
        try await repository.checkAlarmSchedule(repair: repair)
    }

    public func notificationAuthorizationStatus() async -> RoutineNotificationAuthorizationStatus {
        await repository.notificationAuthorizationStatus()
    }

    public func requestNotificationAuthorization() async throws -> RoutineNotificationAuthorizationStatus {
        try await repository.requestNotificationAuthorization()
    }

    public func saveRoutine(_ routine: HydrationRoutine) async throws {
        try await repository.saveRoutine(routine)
    }

    public func deleteRoutine(id: UUID) async throws {
        try await repository.deleteRoutine(id: id)
    }
}
