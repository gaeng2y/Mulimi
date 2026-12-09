import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater.Account"

let project = Project(
    name: "Account",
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
            name: "AccountModel",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Model",
            deploymentTargets: .iOS("26.0"),
            sources: ["Model/Sources/**"]
        ),
        .target(
            name: "AccountInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Interface",
            deploymentTargets: .iOS("26.0"),
            sources: ["Interface/Sources/**"],
            dependencies: [
                .target(name: "AccountModel")
            ]
        ),
        .target(
            name: "AccountImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Implement",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/**"],
            dependencies: [
                .target(name: "AccountInterface"),
                .target(name: "AccountModel"),
                .project(
                    target: "HydrationReminderInterface",
                    path: .relativeToRoot("Project/Features/HydrationReminder")
                ),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .project(target: "MulimiAnalyticsInterface", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiCloudKitImplement", path: .relativeToRoot("Project/Core/CloudKit")),
                .project(target: "MulimiCloudKitInterface", path: .relativeToRoot("Project/Core/CloudKit")),
                .project(target: "MulimiKeychainImplement", path: .relativeToRoot("Project/Core/Keychain")),
                .project(target: "MulimiKeychainInterface", path: .relativeToRoot("Project/Core/Keychain")),
                .project(target: "MulimiPlatformInterface", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "RoutineInterface", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "UtilsImplement", path: .relativeToRoot("Project/Shared/Utils"))
            ]
        ),
        .target(
            name: "AccountTesting",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Testing",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Sources/**"],
            dependencies: [
                .target(name: "AccountInterface"),
                .target(name: "AccountModel")
            ]
        ),
        .target(
            name: "AccountImplementTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleId).ImplementTests",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Tests/**"],
            dependencies: [
                .target(name: "AccountImplement"),
                .target(name: "AccountInterface"),
                .target(name: "AccountModel"),
                .target(name: "AccountTesting"),
                .project(
                    target: "HydrationReminderTesting",
                    path: .relativeToRoot("Project/Features/HydrationReminder")
                ),
                .project(target: "MulimiAnalyticsTesting", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiPlatformImplement", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "MulimiPlatformInterface", path: .relativeToRoot("Project/Core/Platform")),
                .project(target: "RoutineInterface", path: .relativeToRoot("Project/Features/Routine")),
                .project(target: "RoutineModel", path: .relativeToRoot("Project/Features/Routine"))
            ]
        )
    ]
)
