import Foundation
import RoutineModel

public protocol HydrationRoutineAdherenceUseCase: Sendable {
    func weeklyInsight(
        referenceDate: Date,
        calendar: Calendar
    ) async throws -> HydrationRoutineAdherenceInsight
}
