import SwiftUI
import WatchDependencyInjectionImplement

@main
@MainActor
struct MulimiWatchApp: App {
    private let rootView = WatchDIContainer().makeRootView()

    var body: some Scene {
        WindowGroup {
            rootView
        }
    }
}
