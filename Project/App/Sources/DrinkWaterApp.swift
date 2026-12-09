//
//  DrinkWaterApp.swift
//  DrinkWater
//
//  Created by Kyeongmo Yang on 2023/06/24.
//

import AccountImplement
import DependencyInjectionImplement
import HydrationImplement
import HydrationReminderImplement
import MulimiNavigationImplement
import SwiftUI

@main
struct DrinkWaterApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            let appSession = DIContainer.shared.resolve(AppSession.self)
            let coordinator = DIContainer.shared.resolve(AppCoordinator.self)
            RootView(
                appSession: appSession,
                authenticationViewModel: DIContainer.shared.resolve(AuthenticationViewModel.self),
                onboardingViewModel: DIContainer.shared.resolve(OnboardingViewModel.self),
                hydrationReminderPermissionViewModel: DIContainer.shared.resolve(
                    HydrationReminderPermissionViewModel.self
                ),
                healthKitPermissionViewModel: DIContainer.shared.resolve(HealthKitPermissionViewModel.self)
            ) {
                ContentView()
            }
            .onOpenURL { url in
                coordinator.handleDeepLink(url)
            }
            .onChange(of: appSession.isAuthenticated) { _, isAuthenticated in
                if !isAuthenticated {
                    coordinator.showDrinkTab()
                }
            }
        }
    }
}
