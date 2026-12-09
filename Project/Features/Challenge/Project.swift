import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater.Challenge"

let project = Project(
    name: "Challenge",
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
            name: "ChallengeModel",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Model",
            deploymentTargets: .iOS("26.0"),
            sources: ["Model/Sources/**"],
            dependencies: [
                .project(target: "RoutineModel", path: .relativeToRoot("Project/Features/Routine"))
            ]
        ),
        .target(
            name: "ChallengeInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Interface",
            deploymentTargets: .iOS("26.0"),
            sources: ["Interface/Sources/**"],
            dependencies: [
                .target(name: "ChallengeModel"),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration"))
            ]
        ),
        .target(
            name: "ChallengeImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Implement",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/**"],
            dependencies: [
                .target(name: "ChallengeInterface"),
                .target(name: "ChallengeModel"),
                .project(target: "HydrationInterface", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .project(target: "MulimiAnalyticsInterface", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiUISystemImplement", path: .relativeToRoot("Project/Shared/MulimiUISystem")),
                .project(target: "RoutineInterface", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineModel", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "UtilsImplement", path: .relativeToRoot("Project/Shared/Utils"))
            ]
        ),
        .target(
            name: "ChallengeTesting",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Testing",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Sources/**"],
            dependencies: [
                .target(name: "ChallengeInterface"),
                .target(name: "ChallengeModel"),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration"))
            ]
        ),
        .target(
            name: "ChallengeImplementTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleId).ImplementTests",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Tests/**"],
            dependencies: [
                .target(name: "ChallengeImplement"),
                .target(name: "ChallengeInterface"),
                .target(name: "ChallengeModel"),
                .target(name: "ChallengeTesting"),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationTesting", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .project(target: "RoutineImplement", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineModel", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineTesting", path: .relativeToRoot("Project/Features/Routine"))
            ]
        )
    ]
)
