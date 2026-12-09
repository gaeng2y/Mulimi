import HydrationReminderModel

public protocol HydrationReminderUseCase: Sendable {
    func authorizationStatus() async -> HydrationReminderAuthorizationStatus
    func requestAuthorizationAndSyncReminders() async throws -> HydrationReminderAuthorizationStatus
    func syncReminders() async
    func cancelReminders() async
    func hasSeenPermissionPriming() -> Bool
    func markPermissionPrimingSeen()
}
