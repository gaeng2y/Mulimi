//
//  TestingAssembly.swift
//  DependencyInjectionTesting
//
//  Created by Kyeongmo Yang on 9/17/25.
//

import AccountDomain
import ChallengeDomain
import MulimiAnalytics
import HydrationDomain
import RoutineDomain
import HydrationReminderInterface
import Swinject

public final class TestingAssembly: Assembly {
    public init() {}

    public func assemble(container: Container) {
        // MARK: - Mock UseCases for Testing
        container.register(DrinkWaterUseCase.self) { _ in
            MockDrinkWaterUseCaseForTesting()
        }

        container.register(HealthKitUseCase.self) { _ in
            MockHealthKitUseCaseForTesting()
        }

        container.register(UserPreferencesUseCase.self) { _ in
            MockUserPreferencesUseCaseForTesting()
        }
        container.register(HydrationProgressUseCase.self) { _ in
            MockHydrationProgressUseCaseForTesting()
        }
        container.register(HydrationNextActionGuideUseCase.self) { _ in
            MockHydrationNextActionGuideUseCaseForTesting()
        }
        container.register(HydrationRoutineAdherenceUseCase.self) { _ in
            MockHydrationRoutineAdherenceUseCaseForTesting()
        }
        container.register(ChallengeUseCase.self) { _ in
            MockChallengeUseCaseForTesting()
        }
        container.register(PersonalizedChallengeUseCase.self) { _ in
            MockPersonalizedChallengeUseCaseForTesting()
        }
        container.register(RoutineRecommendationUseCase.self) { _ in
            MockRoutineRecommendationUseCaseForTesting()
        }

        container.register(RoutineUseCase.self) { _ in
            MockRoutineUseCaseForTesting()
        }

        container.register(HydrationReminderUseCase.self) { _ in
            MockHydrationReminderUseCaseForTesting()
        }
    }
}
