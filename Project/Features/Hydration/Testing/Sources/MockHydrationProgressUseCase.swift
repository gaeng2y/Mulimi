import Foundation
import HydrationInterface
import HydrationModel

public final class MockHydrationProgressUseCase: HydrationProgressUseCase, @unchecked Sendable {
    public init() {}

    public var readError: Error?
    public var snapshot = HydrationProgressSnapshot(
        dailyGoalML: 2000,
        weeklyAverageML: 0,
        monthlyAverageML: 0,
        weeklyAchievementRate: 0,
        monthlyAchievementRate: 0,
        weeklyAchievedDays: 0,
        monthlyAchievedDays: 0,
        weeklyElapsedDays: 0,
        monthlyElapsedDays: 0,
        currentStreak: 0,
        isEmpty: true
    )

    public private(set) var requestedReferenceDate: Date?
    public private(set) var requestedCalendar: Calendar?

    public func progressSnapshot(referenceDate: Date, calendar: Calendar) async throws -> HydrationProgressSnapshot {
        if let readError { throw readError }
        requestedReferenceDate = referenceDate
        requestedCalendar = calendar
        return snapshot
    }
}
