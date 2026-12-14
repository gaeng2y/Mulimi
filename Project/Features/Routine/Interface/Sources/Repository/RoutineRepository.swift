import Foundation
import RoutineModel

public protocol RoutineRepository: Sendable {
    func fetchRoutines() throws -> [HydrationRoutine]
    func checkAlarmSchedule(repair: Bool) async throws
    func notificationAuthorizationStatus() async -> RoutineNotificationAuthorizationStatus
    func requestNotificationAuthorization() async throws -> RoutineNotificationAuthorizationStatus
    func saveRoutine(_ routine: HydrationRoutine) async throws
    func deleteRoutine(id: UUID) async throws
}
