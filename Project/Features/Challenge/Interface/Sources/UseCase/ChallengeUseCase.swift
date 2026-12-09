import ChallengeModel
import Foundation

public protocol ChallengeUseCase: Sendable {
    func fetchChallenges(referenceDate: Date, calendar: Calendar) async throws -> [HydrationChallenge]
    func fetchBadgeHistories() async -> [HydrationChallengeBadgeHistory]
}
