import Foundation
import SwiftUI

public enum AppTab: Hashable {
    case drink
    case history
    case insight
    case challenge
    case profile
}

@Observable
public final class AppCoordinator: DeepLinkHandling, StackRouting, SheetRouting {
    public var selectedTab: AppTab = .drink
    public var path = NavigationPath()
    public var presentedRoute: AppRoute?
    private var pendingRouteAfterSheet: AppRoute?

    public init() {}

    public func push(_ route: AppRoute) {
        pushRoute(route)
    }

    public func dismissSheet(thenPush route: AppRoute) {
        pendingRouteAfterSheet = route
        dismissSheet()
    }

    public func sheetDidDismiss() {
        guard let route = pendingRouteAfterSheet else { return }
        pendingRouteAfterSheet = nil
        push(route)
    }

    public func showDrinkTab() {
        pendingRouteAfterSheet = nil
        dismissSheet()
        resetPath()
        selectedTab = .drink
    }

    public func handleDeepLink(_ url: URL) {
        guard url.scheme == "mulimi",
              url.host == "hydration",
              url.path == "/record" else {
            return
        }

        showDrinkTab()
    }
}
