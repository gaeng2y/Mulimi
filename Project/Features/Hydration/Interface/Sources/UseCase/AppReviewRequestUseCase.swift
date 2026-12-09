import Foundation

public protocol AppReviewRequestUseCase: Sendable {
    func shouldRequestAfterSuccessfulHydrationRecord(
        previousIntakeML: Double,
        currentIntakeML: Double,
        marketingVersion: String,
        referenceDate: Date,
        calendar: Calendar
    ) async -> Bool

    func recordRequestAttempt(
        marketingVersion: String,
        referenceDate: Date,
        calendar: Calendar
    )
}
