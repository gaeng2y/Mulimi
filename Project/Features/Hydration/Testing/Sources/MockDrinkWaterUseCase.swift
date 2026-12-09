import Foundation
import HydrationInterface
import HydrationModel

public final class MockDrinkWaterUseCase: DrinkWaterUseCase, @unchecked Sendable {
    public init() {}

    public var readError: Error?
    public var readErrorAfterWrite: Error?
    public var failingEventDate: Date?
    public var loggingReadError: Error?
    public var recordedIdempotencyKeys: [String?] = []

    public var currentWaterIntakeMLValue: Double = 0

    public var migrateLegacyDataIfNeededCallCount: Int = 0
    public var drinkWaterCallCount: Int = 0
    public var recordedVolumesML: [Int] = []
    public var resetCallCount: Int = 0
    public var deleteHydrationEventCallCount: Int = 0
    public var deletedHydrationEventIDs: [UUID] = []
    public var drinkWaterResult: HydrationWriteResult = .success
    public var resetResult: HydrationWriteResult = .success
    public var shouldDeleteHydrationEventSucceed = true
    public var shouldSuspendNextDrinkWater = false

    private var hydrationEventsByDay: [String: [HydrationEvent]] = [:]
    private var drinkWaterContinuation: CheckedContinuation<Void, Never>?

    public var hasPendingDrinkWater: Bool {
        drinkWaterContinuation != nil
    }

    public func resumeDrinkWater() {
        drinkWaterContinuation?.resume()
        drinkWaterContinuation = nil
    }

    public var currentWaterIntakeML: Double {
        get async throws {
            if let readError { throw readError }
            return currentWaterIntakeMLValue
        }
    }

    public func waterIntakeForLogging() async throws -> Double {
        if let loggingReadError { throw loggingReadError }
        return try await currentWaterIntakeML
    }

    public func hydrationEvents(on date: Date) async throws -> [HydrationEvent] {
        if let readError { throw readError }
        if let failingEventDate, Calendar.current.isDate(date, inSameDayAs: failingEventDate) {
            throw CocoaError(.fileReadUnknown)
        }
        return hydrationEventsByDay[dayKey(for: date)] ?? []
    }

    public func hydrationEvents(in interval: DateInterval) async throws -> [HydrationEvent] {
        if let readError { throw readError }
        return hydrationEventsByDay.values
            .flatMap { $0 }
            .filter { interval.contains($0.consumedAt) }
            .sorted { $0.consumedAt < $1.consumedAt }
    }

    public func migrateLegacyDataIfNeeded() async {
        migrateLegacyDataIfNeededCallCount += 1
    }

    @discardableResult
    public func drinkWater() async -> HydrationWriteResult {
        await drinkWater(volumeML: HydrationServing.defaultGlassVolumeML)
    }

    @discardableResult
    public func drinkWater(volumeML: Int, idempotencyKey: String? = nil) async -> HydrationWriteResult {
        drinkWaterCallCount += 1
        recordedVolumesML.append(volumeML)
        recordedIdempotencyKeys.append(idempotencyKey)
        if shouldSuspendNextDrinkWater {
            shouldSuspendNextDrinkWater = false
            await withCheckedContinuation { continuation in
                drinkWaterContinuation = continuation
            }
        }

        guard drinkWaterResult.isSuccess else {
            return drinkWaterResult
        }

        currentWaterIntakeMLValue += Double(volumeML)
        let now = Date.now
        hydrationEventsByDay[dayKey(for: now), default: []].append(
            HydrationEvent(
                id: UUID(),
                consumedAt: now,
                volumeML: volumeML
            )
        )
        readError = readErrorAfterWrite
        return drinkWaterResult
    }

    @discardableResult
    public func reset() async -> HydrationWriteResult {
        resetCallCount += 1
        guard resetResult.isSuccess else {
            return resetResult
        }

        currentWaterIntakeMLValue = 0
        hydrationEventsByDay.removeAll()
        readError = readErrorAfterWrite
        return resetResult
    }

    public func deleteHydrationEvent(id: UUID) async -> Bool {
        deleteHydrationEventCallCount += 1
        deletedHydrationEventIDs.append(id)

        guard shouldDeleteHydrationEventSucceed else {
            return false
        }

        for key in Array(hydrationEventsByDay.keys) {
            guard let index = hydrationEventsByDay[key]?.firstIndex(where: {
                $0.id == id && $0.isOwnedByCurrentApp
            }) else {
                continue
            }

            let event = hydrationEventsByDay[key]?.remove(at: index)
            currentWaterIntakeMLValue = max(currentWaterIntakeMLValue - Double(event?.volumeML ?? 0), 0)
            return true
        }

        return false
    }

    public func setHydrationEvents(_ events: [HydrationEvent], on date: Date) {
        hydrationEventsByDay[dayKey(for: date)] = events
        currentWaterIntakeMLValue = hydrationEventsByDay.values
            .flatMap { $0 }
            .reduce(0) { $0 + Double($1.volumeML) }
    }

    private func dayKey(for date: Date) -> String {
        let dayStart = Calendar.current.startOfDay(for: date)
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: dayStart)
    }
}
