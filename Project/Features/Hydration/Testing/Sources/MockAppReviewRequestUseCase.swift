import Foundation
import HydrationInterface

public final class MockAppReviewRequestUseCase: AppReviewRequestUseCase, @unchecked Sendable {
    public init() {}

    public var shouldRequestValue = false
    public private(set) var eligibilityCallCount = 0
    public private(set) var recordAttemptCallCount = 0
    public private(set) var previousIntakeML: Double?
    public private(set) var currentIntakeML: Double?
    public private(set) var eligibilityMarketingVersion: String?
    public private(set) var eligibilityReferenceDate: Date?
    public private(set) var attemptedMarketingVersion: String?
    public private(set) var attemptReferenceDate: Date?

    public func shouldRequestAfterSuccessfulHydrationRecord(
        previousIntakeML: Double,
        currentIntakeML: Double,
        marketingVersion: String,
        referenceDate: Date,
        calendar: Calendar
    ) async -> Bool {
        eligibilityCallCount += 1
        self.previousIntakeML = previousIntakeML
        self.currentIntakeML = currentIntakeML
        eligibilityMarketingVersion = marketingVersion
        eligibilityReferenceDate = referenceDate
        return shouldRequestValue
    }

    public func recordRequestAttempt(
        marketingVersion: String,
        referenceDate: Date,
        calendar: Calendar
    ) {
        recordAttemptCallCount += 1
        attemptedMarketingVersion = marketingVersion
        attemptReferenceDate = referenceDate
    }
}
