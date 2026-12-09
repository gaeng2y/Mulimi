public enum HydrationReminderLogResult: Equatable, Sendable {
    case saved
    case goalExceeded
    case failed(HydrationWriteFailureReason)
}
