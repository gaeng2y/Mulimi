import ChallengeInterface
import ChallengeModel
import Foundation

public final class MockChallengeRepository: ChallengeRepository, @unchecked Sendable {
    public init() {}

    private var badgeHistories: [HydrationChallengeBadgeHistory] = []

    public private(set) var fetchBadgeHistoriesCallCount = 0
    public private(set) var saveBadgeHistoriesCallCount = 0
    public private(set) var lastSavedBadgeHistories: [HydrationChallengeBadgeHistory] = []

    public func fetchBadgeHistories() -> [HydrationChallengeBadgeHistory] {
        fetchBadgeHistoriesCallCount += 1
        return badgeHistories
    }

    public func saveBadgeHistories(_ histories: [HydrationChallengeBadgeHistory]) {
        saveBadgeHistoriesCallCount += 1
        badgeHistories = histories
        lastSavedBadgeHistories = histories
    }

    public func setBadgeHistories(_ histories: [HydrationChallengeBadgeHistory]) {
        badgeHistories = histories
    }
}
