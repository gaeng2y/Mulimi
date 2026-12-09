import Foundation

public struct HealthQuantitySample: Sendable {
    public let id: UUID
    public let startDate: Date
    public let value: Double
    public let isOwnedByCurrentApp: Bool

    public init(id: UUID, startDate: Date, value: Double, isOwnedByCurrentApp: Bool) {
        self.id = id
        self.startDate = startDate
        self.value = value
        self.isOwnedByCurrentApp = isOwnedByCurrentApp
    }
}

public enum HealthQuantityStoreError: Error, Sendable {
    case invalidObjectType
    case permissionDenied
    case incompleteQuery
    case internalError
}
