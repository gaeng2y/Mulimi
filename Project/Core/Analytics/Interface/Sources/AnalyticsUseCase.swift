import MulimiAnalyticsModel

public protocol AnalyticsUseCase: Sendable {
    func track(_ event: ProductAnalyticsEvent)
    func reset()
}

public extension AnalyticsUseCase {
    func reset() {}
}

public struct NoOpAnalyticsUseCase: AnalyticsUseCase {
    public init() {}

    public func track(_ event: ProductAnalyticsEvent) {}
}
