import ChallengeInterface
import ChallengeModel
import Foundation

public final class MockChallengeUseCase: ChallengeUseCase, @unchecked Sendable {
    public init() {}

    public var challenges: [HydrationChallenge] = []
    public var badgeHistories: [HydrationChallengeBadgeHistory] = []
    public private(set) var requestedReferenceDate: Date?
    public private(set) var fetchBadgeHistoriesCallCount = 0

    public func fetchChallenges(referenceDate: Date, calendar: Calendar) async throws -> [HydrationChallenge] {
        requestedReferenceDate = referenceDate
        return challenges
    }

    public func fetchBadgeHistories() async -> [HydrationChallengeBadgeHistory] {
        fetchBadgeHistoriesCallCount += 1
        return badgeHistories
    }
}
