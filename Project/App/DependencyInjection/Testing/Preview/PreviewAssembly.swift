//
//  PreviewAssembly.swift
//  DependencyInjectionPreview
//
//  Created by Kyeongmo Yang on 9/17/25.
//

import AccountImplement
import AccountInterface
import ChallengeImplement
import ChallengeInterface
import HydrationImplement
import HydrationInterface
import HydrationModel
import HydrationReminderImplement
import HydrationReminderInterface
import MulimiNavigationImplement
import MulimiPlatformImplement
import MulimiPlatformInterface
import RoutineImplement
import RoutineInterface
import Swinject

public final class PreviewAssembly: Assembly {
    public init() {}

    public func assemble(container: Container) {
        // MARK: - Mock UseCases
        container.register(AppSession.self) { _ in
            AppSession(isAuthenticated: true)
        }
        .inObjectScope(.container)

        container.register(DrinkWaterUseCase.self) { _ in
            MockDrinkWaterUseCase()
        }

        container.register(HealthKitUseCase.self) { _ in
            MockHealthKitUseCase()
        }

        container.register(BodyProfileUseCase.self) { _ in
            MockBodyProfileUseCase()
        }

        container.register(HydrationGoalRecommendationUseCase.self) { _ in
            MockHydrationGoalRecommendationUseCase()
        }

        container.register(UserPreferencesUseCase.self) { _ in
            MockUserPreferencesUseCase()
        }
        container.register(HydrationProgressUseCase.self) { _ in
            MockHydrationProgressUseCase()
        }
        container.register(HydrationNextActionGuideUseCase.self) { _ in
            MockHydrationNextActionGuideUseCase()
        }
        container.register(HydrationRoutineAdherenceUseCase.self) { _ in
            MockHydrationRoutineAdherenceUseCase()
        }
        container.register(ChallengeUseCase.self) { _ in
            MockChallengeUseCase()
        }
        container.register(PersonalizedChallengeUseCase.self) { _ in
            MockPersonalizedChallengeUseCase()
        }
        container.register(RoutineRecommendationUseCase.self) { _ in
            MockRoutineRecommendationUseCase()
        }

        container.register(SignInUseCase.self) { _ in
            MockSignInUseCase()
        }

        container.register(RoutineUseCase.self) { _ in
            MockRoutineUseCase()
        }

        container.register(HydrationReminderUseCase.self) { _ in
            MockHydrationReminderUseCase()
        }

        container.register((any WidgetTimelineReloading).self) { _ in
            NoOpWidgetTimelineReloader()
        }
        .inObjectScope(.container)

        container.register((any AppInfoProviding).self) { _ in
            StaticAppInfoProvider(appVersion: "2.2.2", appBuildNumber: "25")
        }
        .inObjectScope(.container)

        // MARK: - ViewModels
        container.register(DrinkWaterViewModel.self) { resolver in
            let waterUseCase = resolver.resolve(DrinkWaterUseCase.self)!
            let userPreferencesUseCase = resolver.resolve(UserPreferencesUseCase.self)!
            let nextActionGuideUseCase = resolver.resolve(HydrationNextActionGuideUseCase.self)!
            let widgetTimelineReloader = resolver.resolve((any WidgetTimelineReloading).self)!

            return MainActor.assumeIsolated {
                DrinkWaterViewModel(
                    waterUseCase: waterUseCase,
                    userPreferencesUseCase: userPreferencesUseCase,
                    nextActionGuideUseCase: nextActionGuideUseCase,
                    widgetTimelineReloader: widgetTimelineReloader
                )
            }
        }
        .inObjectScope(.container)

        container.register(HydrationStarterPlanViewModel.self) { resolver in
            let drinkWaterUseCase = resolver.resolve(DrinkWaterUseCase.self)!
            let routineUseCase = resolver.resolve(RoutineUseCase.self)!
            return MainActor.assumeIsolated {
                HydrationStarterPlanViewModel(
                    repository: PreviewStarterPlanRepository(),
                    drinkWaterUseCase: drinkWaterUseCase,
                    routineUseCase: routineUseCase
                )
            }
        }
        .inObjectScope(.container)

        container.register(HydrationRecordListViewModel.self) { resolver in
            HydrationRecordListViewModel(
                useCase: resolver.resolve(DrinkWaterUseCase.self)!,
                userPreferencesUseCase: resolver.resolve(UserPreferencesUseCase.self)!,
                widgetTimelineReloader: resolver.resolve((any WidgetTimelineReloading).self)!
            )
        }

        container.register(HydrationInsightViewModel.self) { resolver in
            let waterUseCase = resolver.resolve(DrinkWaterUseCase.self)!
            let progressUseCase = resolver.resolve(HydrationProgressUseCase.self)!
            let routineAdherenceUseCase = resolver.resolve(HydrationRoutineAdherenceUseCase.self)!
            let routineUseCase = resolver.resolve(RoutineUseCase.self)!

            return MainActor.assumeIsolated {
                HydrationInsightViewModel(
                    waterUseCase: waterUseCase,
                    progressUseCase: progressUseCase,
                    routineAdherenceUseCase: routineAdherenceUseCase,
                    routineUseCase: routineUseCase
                )
            }
        }
        .inObjectScope(.container)

        container.register(ChallengeViewModel.self) { resolver in
            let challengeUseCase = resolver.resolve(ChallengeUseCase.self)!
            let personalizedChallengeUseCase = resolver.resolve(PersonalizedChallengeUseCase.self)!
            let progressUseCase = resolver.resolve(HydrationProgressUseCase.self)!

            return MainActor.assumeIsolated {
                ChallengeViewModel(
                    challengeUseCase: challengeUseCase,
                    personalizedChallengeUseCase: personalizedChallengeUseCase,
                    progressUseCase: progressUseCase
                )
            }
        }
        .inObjectScope(.container)

        container.register(ProfileRoutineViewModel.self) { resolver in
            let routineUseCase = resolver.resolve(RoutineUseCase.self)!
            let routineRecommendationUseCase = resolver.resolve(RoutineRecommendationUseCase.self)!
            let drinkWaterUseCase = resolver.resolve(DrinkWaterUseCase.self)!
            let userPreferencesUseCase = resolver.resolve(UserPreferencesUseCase.self)!

            return MainActor.assumeIsolated {
                ProfileRoutineViewModel(
                    routineUseCase: routineUseCase,
                    routineRecommendationUseCase: routineRecommendationUseCase,
                    drinkWaterUseCase: drinkWaterUseCase,
                    userPreferencesUseCase: userPreferencesUseCase
                )
            }
        }
        .inObjectScope(.container)

        // MARK: - Navigation (Preview)
        container.register(AppCoordinator.self) { _ in
            AppCoordinator()
        }
        .inObjectScope(.container)

        // MARK: - Authentication (Preview)
        container.register(AuthenticationViewModel.self) { resolver in
            AuthenticationViewModel(
                signInUseCase: resolver.resolve(SignInUseCase.self)!,
                appSession: resolver.resolve(AppSession.self)!
            )
        }
        .inObjectScope(.container)

        container.register(OnboardingViewModel.self) { resolver in
            let userPreferencesUseCase = resolver.resolve(UserPreferencesUseCase.self)!

            return MainActor.assumeIsolated {
                OnboardingViewModel(userPreferencesUseCase: userPreferencesUseCase)
            }
        }

        container.register(HydrationReminderPermissionViewModel.self) { resolver in
            let hydrationReminderUseCase = resolver.resolve(HydrationReminderUseCase.self)!

            return MainActor.assumeIsolated {
                HydrationReminderPermissionViewModel(
                    hydrationReminderUseCase: hydrationReminderUseCase
                )
            }
        }
        .inObjectScope(.container)

        container.register(HealthKitPermissionViewModel.self) { resolver in
            let healthKitUseCase = resolver.resolve(HealthKitUseCase.self)!

            return MainActor.assumeIsolated {
                HealthKitPermissionViewModel(
                    healthKitUseCase: healthKitUseCase
                )
            }
        }
        .inObjectScope(.container)

        container.register(BodyProfileViewModel.self) { resolver in
            let bodyProfileUseCase = resolver.resolve(BodyProfileUseCase.self)!

            return MainActor.assumeIsolated {
                BodyProfileViewModel(
                    bodyProfileUseCase: bodyProfileUseCase
                )
            }
        }
        .inObjectScope(.container)

        container.register(HydrationGoalRecommendationViewModel.self) { resolver in
            let useCase = resolver.resolve(HydrationGoalRecommendationUseCase.self)!
            let progressUseCase = resolver.resolve(HydrationProgressUseCase.self)!

            return MainActor.assumeIsolated {
                HydrationGoalRecommendationViewModel(
                    useCase: useCase,
                    progressUseCase: progressUseCase
                )
            }
        }
        .inObjectScope(.container)

        // MARK: - Settings (Preview)
        container.register(SettingsViewModel.self) { resolver in
            SettingsViewModel(
                userPreferencesUseCase: resolver.resolve(UserPreferencesUseCase.self)!,
                signInUseCase: resolver.resolve(SignInUseCase.self)!,
                hydrationReminderUseCase: resolver.resolve(HydrationReminderUseCase.self)!,
                routineUseCase: resolver.resolve(RoutineUseCase.self)!,
                appSession: resolver.resolve(AppSession.self)!,
                widgetTimelineReloader: resolver.resolve((any WidgetTimelineReloading).self)!,
                appInfoProvider: resolver.resolve((any AppInfoProviding).self)!
            )
        }
    }
}

private final class PreviewStarterPlanRepository: HydrationStarterPlanRepository, @unchecked Sendable {
    private var plan: HydrationStarterPlan?

    func fetchPlan() -> HydrationStarterPlan? { plan }

    func savePlan(_ plan: HydrationStarterPlan) {
        self.plan = plan
    }
}
