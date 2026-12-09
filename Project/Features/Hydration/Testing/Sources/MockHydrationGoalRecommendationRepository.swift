import HydrationInterface
import HydrationModel

public final class MockHydrationGoalRecommendationRepository: HydrationGoalRecommendationRepository, @unchecked Sendable {
    public init() {}

    public var unavailableReason: HydrationGoalRecommendationUnavailableReason?
    public var recommendationToReturn = HydrationGoalRecommendation(
        input: HydrationGoalRecommendationInput(
            heightCM: 170,
            weightKG: 60,
            currentGoalML: 2_000,
            recentAverageIntakeML: 1_500,
            recentRecordedDays: 6,
            recentGoalAchievementDays: 3,
            analysisDays: 7
        ),
        recommendedLimitML: 2_250,
        summary: "추천 요약",
        reasons: ["이유 1", "이유 2"],
        caution: nil
    )
    public var generateRecommendationError: Error?

    public private(set) var generateRecommendationCallCount = 0
    public private(set) var capturedInput: HydrationGoalRecommendationInput?

    public func availability() -> HydrationGoalRecommendationUnavailableReason? {
        unavailableReason
    }

    public func generateRecommendation(
        for input: HydrationGoalRecommendationInput
    ) async throws -> HydrationGoalRecommendation {
        generateRecommendationCallCount += 1
        capturedInput = input

        if let generateRecommendationError {
            throw generateRecommendationError
        }

        return recommendationToReturn
    }
}
