import Foundation
import HydrationModel

public protocol HydrationNextActionGuideUseCase: Sendable {
    func guide(referenceDate: Date, calendar: Calendar) async throws -> HydrationNextActionGuide
}
