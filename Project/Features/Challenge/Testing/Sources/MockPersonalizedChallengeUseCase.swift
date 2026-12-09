import ChallengeInterface
import ChallengeModel
import Foundation
import HydrationModel

public final class MockPersonalizedChallengeUseCase: PersonalizedChallengeUseCase, @unchecked Sendable {
    public init() {}

    public var challenges: [PersonalizedHydrationChallenge] = []
    public private(set) var requestedReferenceDate: Date?

    public func fetchPersonalizedChallenges(
        snapshot: HydrationProgressSnapshot,
        referenceDate: Date,
        calendar: Calendar
    ) async throws -> [PersonalizedHydrationChallenge] {
        requestedReferenceDate = referenceDate
        return challenges
    }
}
