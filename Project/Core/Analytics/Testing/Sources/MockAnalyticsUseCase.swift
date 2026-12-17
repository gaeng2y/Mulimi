import MulimiAnalyticsInterface
import MulimiAnalyticsModel

public final class MockAnalyticsUseCase: AnalyticsUseCase, @unchecked Sendable {
    public init() {}

    public private(set) var trackedEvents: [ProductAnalyticsEvent] = []
    public private(set) var resetCallCount = 0

    public func track(_ event: ProductAnalyticsEvent) {
        trackedEvents.append(event)
    }

    public func reset() {
        resetCallCount += 1
    }
}
