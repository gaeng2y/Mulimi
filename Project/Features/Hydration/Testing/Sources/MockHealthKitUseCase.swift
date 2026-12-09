import Foundation
import HydrationInterface
import HydrationModel

public final class MockHealthKitUseCase: HealthKitUseCase, @unchecked Sendable {
    public init() {}

    public var authorizationStatusValue: HealthKitAuthorizationStatus = .notDetermined
    public var bodyProfileToReturn: BodyProfile = .empty

    public private(set) var requestAuthorizationCallCount = 0
    public private(set) var drinkWaterCallCount = 0
    public private(set) var resetCallCount = 0
    public private(set) var fetchHistoryCallCount = 0
    public private(set) var fetchBodyProfileCallCount = 0

    public var requestAuthorizationError: Error?
    public var drinkWaterError: Error?
    public var resetError: Error?
    public var fetchHistoryError: Error?
    public var fetchBodyProfileError: Error?
    public var authorizationStatusAfterRequest: HealthKitAuthorizationStatus = .sharingAuthorized

    public var historyToReturn: [HydrationRecord] = []

    public private(set) var capturedFetchStartDate: Date?
    public private(set) var capturedFetchEndDate: Date?

    public var authorisationStatus: HealthKitAuthorizationStatus {
        authorizationStatusValue
    }

    public func requestAuthorization() async throws {
        requestAuthorizationCallCount += 1
        if let requestAuthorizationError {
            throw requestAuthorizationError
        }
        authorizationStatusValue = authorizationStatusAfterRequest
    }

    public func drinkWater() async throws {
        drinkWaterCallCount += 1
        if let drinkWaterError {
            throw drinkWaterError
        }
    }

    public func reset() async throws {
        resetCallCount += 1
        if let resetError {
            throw resetError
        }
    }

    public func fetchHistory(from startDate: Date, to endDate: Date) async throws -> [HydrationRecord] {
        fetchHistoryCallCount += 1
        capturedFetchStartDate = startDate
        capturedFetchEndDate = endDate
        if let fetchHistoryError {
            throw fetchHistoryError
        }
        return historyToReturn
    }

    public func fetchBodyProfile() async throws -> BodyProfile {
        fetchBodyProfileCallCount += 1
        if let fetchBodyProfileError {
            throw fetchBodyProfileError
        }
        return bodyProfileToReturn
    }
}
