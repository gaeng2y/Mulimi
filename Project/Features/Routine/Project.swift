import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater.Routine"

let project = Project(
    name: "Routine",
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
            name: "RoutineModel",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Model",
            deploymentTargets: .iOS("26.0"),
            sources: ["Model/Sources/**"],
            dependencies: [
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration"))
            ]
        ),
        .target(
            name: "RoutineInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Interface",
            deploymentTargets: .iOS("26.0"),
            sources: ["Interface/Sources/**"],
            dependencies: [
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration")),
                .target(name: "RoutineModel")
            ]
        ),
        .target(
            name: "RoutineImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Implement",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/**"],
            dependencies: [
                .project(target: "AccountInterface", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "HydrationInterface", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .project(target: "MulimiAnalyticsInterface", path: .relativeToRoot("Project/Core/Analytics")),
                .target(name: "RoutineInterface"),
                .target(name: "RoutineModel"),
                .project(target: "UtilsImplement", path: .relativeToRoot("Project/Shared/Utils"))
            ]
        ),
        .target(
            name: "RoutineTesting",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Testing",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Sources/**"],
            dependencies: [
                .target(name: "RoutineInterface"),
                .target(name: "RoutineModel")
            ]
        ),
        .target(
            name: "RoutineImplementTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleId).ImplementTests",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Tests/**"],
            dependencies: [
                .project(target: "AccountInterface", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountModel", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountTesting", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "HydrationInterface", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationTesting", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .target(name: "RoutineImplement"),
                .target(name: "RoutineInterface"),
                .target(name: "RoutineModel"),
                .target(name: "RoutineTesting")
            ]
        )
    ]
)
