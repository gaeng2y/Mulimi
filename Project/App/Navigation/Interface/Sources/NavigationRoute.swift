import MulimiNavigationModel

public protocol NavigationRoute: Hashable, Identifiable {
    var presentationStyle: NavigationPresentationStyle { get }
}

extension AppRoute: NavigationRoute {}
