import Foundation

public enum AnalyticsParameterValue: Equatable, Sendable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
}

public struct ProductAnalyticsEvent: Equatable, Sendable {
    public let name: String
    public let parameters: [String: AnalyticsParameterValue]

    public init(
        name: String,
        parameters: [String: AnalyticsParameterValue] = [:]
    ) {
        self.name = name
        self.parameters = parameters
    }
}

private enum AnalyticsParameterName {
    static let source = "source"
    static let context = "context"
    static let status = "status"
    static let servingType = "serving_type"
    static let failureReason = "failure_reason"
    static let enabled = "enabled"
    static let weekdayCount = "weekday_count"
    static let action = "action"
    static let challengeKind = "challenge_kind"
}

public extension ProductAnalyticsEvent {
    static func onboardingCompleted(source: String = "onboarding") -> ProductAnalyticsEvent {
        ProductAnalyticsEvent(
            name: "onboarding_completed",
            parameters: [
                AnalyticsParameterName.source: .string(source)
            ]
        )
    }

    static func waterLogged(source: String, servingType: String) -> ProductAnalyticsEvent {
        ProductAnalyticsEvent(
            name: "water_logged",
            parameters: [
                AnalyticsParameterName.source: .string(source),
                AnalyticsParameterName.servingType: .string(servingType)
            ]
        )
    }

    static func waterLogFailed(
        source: String,
        servingType: String,
        failureReason: String
    ) -> ProductAnalyticsEvent {
        ProductAnalyticsEvent(
            name: "water_log_failed",
            parameters: [
                AnalyticsParameterName.source: .string(source),
                AnalyticsParameterName.servingType: .string(servingType),
                AnalyticsParameterName.failureReason: .string(failureReason)
            ]
        )
    }

    static func appReviewRequestAttempted(
        source: String,
        context: String
    ) -> ProductAnalyticsEvent {
        ProductAnalyticsEvent(
            name: "app_review_request_attempted",
            parameters: [
                AnalyticsParameterName.source: .string(source),
                AnalyticsParameterName.context: .string(context)
            ]
        )
    }

    static func routineCreated(
        source: String,
        enabled: Bool,
        weekdayCount: Int
    ) -> ProductAnalyticsEvent {
        routineEvent(
            name: "routine_created",
            source: source,
            enabled: enabled,
            weekdayCount: weekdayCount
        )
    }

    static func routineUpdated(
        source: String,
        enabled: Bool,
        weekdayCount: Int
    ) -> ProductAnalyticsEvent {
        routineEvent(
            name: "routine_updated",
            source: source,
            enabled: enabled,
            weekdayCount: weekdayCount
        )
    }

    static func routineDeleted(
        source: String,
        enabled: Bool,
        weekdayCount: Int
    ) -> ProductAnalyticsEvent {
        routineEvent(
            name: "routine_deleted",
            source: source,
            enabled: enabled,
            weekdayCount: weekdayCount
        )
    }

    static func insightCTATapped(
        source: String,
        context: String,
        action: String
    ) -> ProductAnalyticsEvent {
        ProductAnalyticsEvent(
            name: "insight_cta_tapped",
            parameters: [
                AnalyticsParameterName.source: .string(source),
                AnalyticsParameterName.context: .string(context),
                AnalyticsParameterName.action: .string(action)
            ]
        )
    }

    static func challengeCTATapped(
        source: String,
        challengeKind: String,
        action: String
    ) -> ProductAnalyticsEvent {
        ProductAnalyticsEvent(
            name: "challenge_cta_tapped",
            parameters: [
                AnalyticsParameterName.source: .string(source),
                AnalyticsParameterName.challengeKind: .string(challengeKind),
                AnalyticsParameterName.action: .string(action)
            ]
        )
    }

    static func dailyGoalChanged(source: String) -> ProductAnalyticsEvent {
        ProductAnalyticsEvent(name: "daily_goal_changed", parameters: [AnalyticsParameterName.source: .string(source)])
    }

    private static func routineEvent(
        name: String,
        source: String,
        enabled: Bool,
        weekdayCount: Int
    ) -> ProductAnalyticsEvent {
        ProductAnalyticsEvent(
            name: name,
            parameters: [
                AnalyticsParameterName.source: .string(source),
                AnalyticsParameterName.enabled: .bool(enabled),
                AnalyticsParameterName.weekdayCount: .int(weekdayCount)
            ]
        )
    }
}
