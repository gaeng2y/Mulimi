import Foundation
import RoutineInterface
import RoutineModel

public final class MockRoutineRecommendationUseCaseForTesting: RoutineRecommendationUseCase, @unchecked Sendable {
    public var recommendations: [HydrationRoutineRecommendation] = []

    public init() {}

    public func fetchRecommendations(
        referenceDate: Date,
        calendar: Calendar
    ) async -> [HydrationRoutineRecommendation] {
        recommendations
    }
}
