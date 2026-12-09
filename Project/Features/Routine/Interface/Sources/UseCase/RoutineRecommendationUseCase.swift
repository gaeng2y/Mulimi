import Foundation
import RoutineModel

public protocol RoutineRecommendationUseCase: Sendable {
    func fetchRecommendations(
        referenceDate: Date,
        calendar: Calendar
    ) async throws -> [HydrationRoutineRecommendation]
}
