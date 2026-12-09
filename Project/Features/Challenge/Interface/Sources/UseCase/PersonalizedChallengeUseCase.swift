import ChallengeModel
import Foundation
import HydrationModel

public protocol PersonalizedChallengeUseCase: Sendable {
    func fetchPersonalizedChallenges(
        snapshot: HydrationProgressSnapshot,
        referenceDate: Date,
        calendar: Calendar
    ) async throws -> [PersonalizedHydrationChallenge]
}
