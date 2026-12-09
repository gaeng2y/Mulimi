import Foundation
import RoutineModel

public enum AppRoute: Hashable, Identifiable, Sendable {
    case hydrationStarterPlan
    case profileRoutineAction(RoutineActionIntent)

    public var id: String {
        switch self {
        case .hydrationStarterPlan:
            return "hydration_starter_plan"
        case let .profileRoutineAction(action):
            return "profile_routine_\(action.id)"
        }
    }

    public var presentationStyle: NavigationPresentationStyle {
        switch self {
        case .hydrationStarterPlan:
            return .sheet
        case .profileRoutineAction:
            return .push
        }
    }
}

private extension RoutineActionIntent {
    var id: String {
        switch self {
        case .create:
            return "create"
        case let .edit(routineID):
            return "edit_\(routineID.uuidString)"
        }
    }
}
