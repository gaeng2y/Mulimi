import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater.WatchHydration"

let project = Project(
    name: "WatchHydration",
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
            name: "WatchHydrationModel",
            destinations: [.appleWatch],
            product: .framework,
            bundleId: "\(bundleId).Model",
            deploymentTargets: .watchOS("26.0"),
            sources: .paths([
                .relativeToCurrentFile("Model/Sources/**"),
                .relativeToRoot("Project/Features/Hydration/Model/Sources/HydrationNextActionGuide.swift"),
                .relativeToRoot("Project/Features/Hydration/Model/Sources/HydrationServing.swift"),
                .relativeToRoot("Project/Features/Hydration/Model/Sources/HydrationWriteResult.swift")
            ])
        ),
        .target(
            name: "WatchHydrationInterface",
            destinations: [.appleWatch],
            product: .framework,
            bundleId: "\(bundleId).Interface",
            deploymentTargets: .watchOS("26.0"),
            sources: ["Interface/Sources/**"],
            dependencies: [
                .target(name: "WatchHydrationModel")
            ]
        ),
        .target(
            name: "WatchHydrationImplement",
            destinations: [.appleWatch],
            product: .framework,
            bundleId: "\(bundleId).Implement",
            deploymentTargets: .watchOS("26.0"),
            sources: ["Implement/**"],
            dependencies: [
                .project(target: "MulimiCloudKitImplement", path: .relativeToRoot("Project/Core/CloudKit")),
                .project(target: "MulimiCloudKitInterface", path: .relativeToRoot("Project/Core/CloudKit")),
                .project(target: "MulimiHealthKitImplement", path: .relativeToRoot("Project/Core/HealthKit")),
                .project(target: "MulimiHealthKitInterface", path: .relativeToRoot("Project/Core/HealthKit")),
                .project(target: "MulimiHealthKitModel", path: .relativeToRoot("Project/Core/HealthKit")),
                .target(name: "WatchHydrationInterface"),
                .target(name: "WatchHydrationModel")
            ]
        ),
        .target(
            name: "WatchHydrationTesting",
            destinations: [.appleWatch],
            product: .framework,
            bundleId: "\(bundleId).Testing",
            deploymentTargets: .watchOS("26.0"),
            sources: ["Testing/Sources/**"],
            dependencies: [
                .target(name: "WatchHydrationInterface"),
                .target(name: "WatchHydrationModel")
            ]
        ),
        .target(
            name: "WatchHydrationImplementTests",
            destinations: [.appleWatch],
            product: .unitTests,
            bundleId: "\(bundleId).ImplementTests",
            deploymentTargets: .watchOS("26.0"),
            sources: ["Testing/Tests/**"],
            dependencies: [
                .project(target: "MulimiHealthKitImplement", path: .relativeToRoot("Project/Core/HealthKit")),
                .project(target: "MulimiHealthKitInterface", path: .relativeToRoot("Project/Core/HealthKit")),
                .project(target: "MulimiHealthKitModel", path: .relativeToRoot("Project/Core/HealthKit")),
                .target(name: "WatchHydrationImplement"),
                .target(name: "WatchHydrationInterface"),
                .target(name: "WatchHydrationModel"),
                .target(name: "WatchHydrationTesting")
            ]
        )
    ]
)
