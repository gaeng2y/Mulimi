import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater.Hydration"

let project = Project(
    name: "Hydration",
    organizationName: "gaeng2y",
    settings: .settings(
        base: [
            "APP_MARKETING_VERSION": .string(AppVersion.marketingVersion),
            "APP_BUILD_NUMBER": .string(AppVersion.buildNumber),
            "SWIFT_VERSION": .string("6.0")
        ],
        configurations: [.debug(name: "Debug"), .release(name: "Release")]
    ),
    targets: [
        .target(
            name: "HydrationModel",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Model",
            deploymentTargets: .iOS("26.0"),
            sources: ["Model/Sources/**"]
        ),
        .target(
            name: "HydrationInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Interface",
            deploymentTargets: .iOS("26.0"),
            sources: ["Interface/Sources/**"],
            dependencies: [
                .target(name: "HydrationModel")
            ]
        ),
        .target(
            name: "HydrationImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Implement",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/**"],
            dependencies: [
                .project(target: "AccountInterface", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountModel", path: .relativeToRoot("Project/Features/Account")),
                .target(name: "HydrationInterface"),
                .target(name: "HydrationModel"),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .project(target: "MulimiAnalyticsInterface", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiAnalyticsModel", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiHealthKitImplement", path: .relativeToRoot("Project/Core/HealthKit")),
                .project(target: "MulimiHealthKitInterface", path: .relativeToRoot("Project/Core/HealthKit")),
                .project(target: "MulimiHealthKitModel", path: .relativeToRoot("Project/Core/HealthKit")),
                .project(target: "MulimiPlatformImplement", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "MulimiPlatformInterface", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "MulimiUISystemImplement", path: .relativeToRoot("Project/Shared/MulimiUISystem")),
                .project(target: "RoutineInterface", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineModel", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "UtilsImplement", path: .relativeToRoot("Project/Shared/Utils"))
            ]
        ),
        .target(
            name: "HydrationTesting",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Testing",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Sources/**"],
            dependencies: [
                .target(name: "HydrationInterface"),
                .target(name: "HydrationModel")
            ]
        ),
        .target(
            name: "HydrationImplementTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleId).ImplementTests",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Tests/**"],
            dependencies: [
                .project(target: "AccountTesting", path: .relativeToRoot("Project/Features/Account")),
                .target(name: "HydrationImplement"),
                .target(name: "HydrationInterface"),
                .target(name: "HydrationModel"),
                .target(name: "HydrationTesting"),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .project(target: "MulimiAnalyticsModel", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiAnalyticsTesting", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiPlatformImplement", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "MulimiPlatformInterface", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "RoutineInterface", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineModel", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineTesting", path: .relativeToRoot("Project/Features/Routine"))
            ]
        )
    ]
)
