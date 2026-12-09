//
//  Project.swift
//  DependencyInjection
//
//  Created by Kyeongmo Yang on 9/17/25.
//

import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater"

let project = Project(
    name: "DependencyInjection",
    organizationName: "gaeng2y",
    settings: .settings(
        base: [
            "APP_MARKETING_VERSION": .string(AppVersion.marketingVersion),
            "APP_BUILD_NUMBER": .string(AppVersion.buildNumber),
            "SWIFT_VERSION": .string("6.0")
        ],
        configurations: [
            .debug(name: "Debug"),
            .release(name: "Release", xcconfig: .relativeToRoot("XCConfig/Release.xcconfig"))
        ]
    ),
    targets: [
        .target(
            name: "DependencyInjectionImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).DependencyInjection",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/**"],
            dependencies: [
                .project(target: "AccountImplement", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountInterface", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountModel", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "ChallengeImplement", path: .relativeToRoot("Project/Features/Challenge")),
                .project(target: "ChallengeInterface", path: .relativeToRoot("Project/Features/Challenge")),
                .project(target: "HydrationImplement", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationInterface", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration")),
                .project(
                    target: "HydrationReminderImplement",
                    path: .relativeToRoot("Project/Features/HydrationReminder")
                ),
                .project(
                    target: "HydrationReminderInterface",
                    path: .relativeToRoot("Project/Features/HydrationReminder")
                ),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .project(target: "MulimiAnalyticsImplement", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiAnalyticsInterface", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiNavigationImplement", path: .relativeToRoot("Project/App")),
                .project(target: "MulimiPlatformImplement", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "MulimiPlatformInterface", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "RoutineImplement", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineInterface", path: .relativeToRoot("Project/Features/Routine")),
                .external(name: "Swinject"),
                .project(target: "UtilsImplement", path: .relativeToRoot("Project/Shared/Utils"))
            ]
        ),
        .target(
            name: "DependencyInjectionModel",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).DependencyInjection.Model",
            deploymentTargets: .iOS("26.0"),
            sources: ["Model/Sources/**"]
        ),
        .target(
            name: "DependencyInjectionTesting",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).DependencyInjection.Testing",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/**"],
            dependencies: [
                .project(target: "AccountImplement", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountInterface", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountModel", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "ChallengeImplement", path: .relativeToRoot("Project/Features/Challenge")),
                .project(target: "ChallengeInterface", path: .relativeToRoot("Project/Features/Challenge")),
                .project(target: "ChallengeModel", path: .relativeToRoot("Project/Features/Challenge")),
                .target(name: "DependencyInjectionImplement"),
                .target(name: "DependencyInjectionModel"),
                .project(target: "HydrationImplement", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationInterface", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration")),
                .project(
                    target: "HydrationReminderImplement",
                    path: .relativeToRoot("Project/Features/HydrationReminder")
                ),
                .project(
                    target: "HydrationReminderInterface",
                    path: .relativeToRoot("Project/Features/HydrationReminder")
                ),
                .project(
                    target: "HydrationReminderTesting",
                    path: .relativeToRoot("Project/Features/HydrationReminder")
                ),
                .project(target: "MulimiNavigationImplement", path: .relativeToRoot("Project/App")),
                .project(target: "MulimiPlatformImplement", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "MulimiPlatformInterface", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "RoutineImplement", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineInterface", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineModel", path: .relativeToRoot("Project/Features/Routine")),
                .external(name: "Swinject")
            ]
        ),
        .target(
            name: "WatchDependencyInjectionImplement",
            destinations: [.appleWatch],
            product: .framework,
            bundleId: "\(bundleId).WatchDependencyInjection",
            deploymentTargets: .watchOS("26.0"),
            sources: ["Watch/Implement/Sources/**"],
            dependencies: [
                .project(
                    target: "WatchHydrationImplement",
                    path: .relativeToRoot("Project/Features/WatchHydration")
                )
            ]
        )
    ]
)
