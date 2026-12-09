import Foundation
import HydrationModel

public protocol HydrationProgressUseCase: Sendable {
    func progressSnapshot(referenceDate: Date, calendar: Calendar) async throws -> HydrationProgressSnapshot
}
