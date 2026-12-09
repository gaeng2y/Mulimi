import Foundation
import HealthKit
import MulimiHealthKitModel

public protocol HealthQuantityStoring: Sendable {
    var isHealthDataAvailable: Bool { get }

    func authorizationStatus(for identifier: HKQuantityTypeIdentifier) -> HKAuthorizationStatus
    func requestAuthorization(
        share: [HKQuantityTypeIdentifier],
        read: [HKQuantityTypeIdentifier]
    ) async throws
    func dailyCumulativeSums(
        of identifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        from startDate: Date,
        to endDate: Date
    ) async throws -> [(date: Date, value: Double)]
    func samples(
        of identifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        from startDate: Date,
        to endDate: Date
    ) async throws -> [HealthQuantitySample]
    func latestValue(of identifier: HKQuantityTypeIdentifier, unit: HKUnit) async throws -> Double?
    @discardableResult
    func save(
        _ value: Double,
        unit: HKUnit,
        of identifier: HKQuantityTypeIdentifier,
        at date: Date,
        syncIdentifier: String?
    ) async throws -> UUID
    func deleteOwnedSample(id: UUID, of identifier: HKQuantityTypeIdentifier) async throws -> Bool
    func deleteOwnedSamples(
        of identifier: HKQuantityTypeIdentifier,
        from startDate: Date,
        to endDate: Date
    ) async throws
}

public extension HealthQuantityStoring {
    @discardableResult
    func save(
        _ value: Double,
        unit: HKUnit,
        of identifier: HKQuantityTypeIdentifier,
        at date: Date
    ) async throws -> UUID {
        try await save(value, unit: unit, of: identifier, at: date, syncIdentifier: nil)
    }
}
