import Foundation
import Synchronization
import WatchHydrationInterface
import WatchHydrationModel

public final class ResetClock: Sendable {
    public init() {}

    private let value = Mutex(Date(timeIntervalSince1970: 1_790_640_000))
    public var date: Date {
        get { value.withLock { $0 } }
        set { value.withLock { $0 = newValue } }
    }
}

public actor ResetUseCase: WatchHydrationUseCase {
    public enum Action { case load, drink, reset }

    private var snapshot: WatchHydrationSnapshot
    private var failure: HydrationWriteFailureReason?
    private var heldAction: Action?
    private var continuation: CheckedContinuation<Void, Never>?
    public var isWaiting: Bool { continuation != nil }
    public private(set) var resetDates: [Date] = []
    public private(set) var loadCount = 0
    public private(set) var drinkCount = 0
    public private(set) var undoCount = 0

    public init(date: Date) {
        let event = WatchHydrationEvent(id: UUID(), consumedAt: date, volumeML: HydrationServing.defaultGlassVolumeML)
        snapshot = WatchHydrationSnapshot(dailyGoalML: 2_000, todayIntakeML: event.volumeML, events: [event])
    }

    public func holdNext(_ action: Action) { heldAction = action }
    public func resume() { continuation?.resume(); continuation = nil }
    public func failReset(with reason: HydrationWriteFailureReason?) { failure = reason }

    public func loadSnapshot(referenceDate: Date) async throws -> WatchHydrationSnapshot {
        loadCount += 1
        await waitIfNeeded(.load)
        return snapshot
    }

    public func drinkWater(referenceDate: Date) async throws -> WatchHydrationMutationResult {
        drinkCount += 1
        await waitIfNeeded(.drink)
        let event = WatchHydrationEvent(id: UUID(), consumedAt: referenceDate, volumeML: HydrationServing.defaultGlassVolumeML)
        snapshot = WatchHydrationSnapshot(
            dailyGoalML: snapshot.dailyGoalML,
            todayIntakeML: snapshot.todayIntakeML + event.volumeML,
            events: snapshot.events + [event]
        )
        return WatchHydrationMutationResult(snapshot: snapshot, writeResult: .success, recordedEvent: event)
    }

    public func undoDrink(id: UUID, referenceDate: Date) async -> WatchHydrationMutationResult {
        undoCount += 1
        return WatchHydrationMutationResult(snapshot: snapshot, writeResult: .success)
    }

    public func reset(referenceDate: Date) async throws -> WatchHydrationMutationResult {
        resetDates.append(referenceDate)
        await waitIfNeeded(.reset)
        if let failure { return WatchHydrationMutationResult(snapshot: snapshot, writeResult: .failure(failure)) }
        snapshot = .empty(dailyGoalML: snapshot.dailyGoalML)
        return WatchHydrationMutationResult(snapshot: snapshot, writeResult: .success)
    }

    private func waitIfNeeded(_ action: Action) async {
        guard heldAction == action else { return }
        heldAction = nil
        await withCheckedContinuation { continuation = $0 }
    }
}
