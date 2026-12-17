import MulimiAnalyticsModel

public protocol AnalyticsRepository: Sendable {
    func track(_ event: ProductAnalyticsEvent)
    func reset()
}

public extension AnalyticsRepository {
    func reset() {}
}

public struct NoOpAnalyticsRepository: AnalyticsRepository {
    public init() {}

    public func track(_ event: ProductAnalyticsEvent) {}
}
