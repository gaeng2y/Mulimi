import HydrationInterface
import HydrationModel

public final class MockBodyProfileUseCase: BodyProfileUseCase, @unchecked Sendable {
    public init() {}

    public var snapshot = BodyProfileSnapshot(
        authorizationStatus: .notDetermined,
        healthKitBodyProfile: .empty,
        manualBodyProfile: .empty,
        resolvedBodyProfile: .empty,
        availability: .needsPermission,
        didFailHealthKitSync: false
    )
    public var requestHealthKitSyncError: Error?

    public private(set) var loadBodyProfileCallCount = 0
    public private(set) var requestHealthKitSyncCallCount = 0

    public func loadBodyProfile() async -> BodyProfileSnapshot {
        loadBodyProfileCallCount += 1
        return snapshot
    }

    public func requestHealthKitSync() async throws -> BodyProfileSnapshot {
        requestHealthKitSyncCallCount += 1
        if let requestHealthKitSyncError {
            throw requestHealthKitSyncError
        }
        return snapshot
    }
}
