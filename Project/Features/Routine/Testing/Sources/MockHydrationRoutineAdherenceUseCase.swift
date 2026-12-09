import Foundation
import RoutineInterface
import RoutineModel

public final class MockHydrationRoutineAdherenceUseCase: HydrationRoutineAdherenceUseCase, @unchecked Sendable {
    public init() {}

    public var insight = HydrationRoutineAdherenceInsight.make(routines: [], events: [])
    public private(set) var requestedReferenceDate: Date?
    public private(set) var requestedCalendar: Calendar?

    public func weeklyInsight(
        referenceDate: Date,
        calendar: Calendar
    ) async throws -> HydrationRoutineAdherenceInsight {
        requestedReferenceDate = referenceDate
        requestedCalendar = calendar
        return insight
    }
}
