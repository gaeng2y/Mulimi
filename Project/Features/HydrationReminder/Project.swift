import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater.HydrationReminder"

let project = Project(
    name: "HydrationReminder",
    organizationName: "gaeng2y",
    settings: .settings(
        base: [
            "APP_MARKETING_VERSION": .string(AppVersion.marketingVersion),
            "APP_BUILD_NUMBER": .string(AppVersion.buildNumber),
            "SWIFT_VERSION": .string("6.0")
        ],
        configurations: [
            .debug(name: "Debug"),
            .release(name: "Release")
        ]
    ),
    targets: [
        .target(
            name: "HydrationReminderModel",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Model",
            deploymentTargets: .iOS("26.0"),
            sources: ["Model/Sources/**"]
        ),
        .target(
            name: "HydrationReminderInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Interface",
            deploymentTargets: .iOS("26.0"),
            sources: ["Interface/Sources/**"],
            dependencies: [.target(name: "HydrationReminderModel")]
        ),
        .target(
            name: "HydrationReminderImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Implement",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/**"],
            dependencies: [
                .target(name: "HydrationReminderInterface"),
                .target(name: "HydrationReminderModel"),
                .project(
                    target: "Localization",
                    path: .relativeToRoot("Project/Shared/Localization")
                ),
                .project(
                    target: "Utils",
                    path: .relativeToRoot("Project/Shared/Utils")
                ),
                .project(
                    target: "MulimiAnalytics",
                    path: .relativeToRoot("Project/Core/Analytics")
                )
            ]
        ),
        .target(
            name: "HydrationReminderTesting",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Testing",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Sources/**"],
            dependencies: [
                .target(name: "HydrationReminderInterface"),
                .target(name: "HydrationReminderModel")
            ]
        ),
        .target(
            name: "HydrationReminderImplementTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleId).Implement.Tests",
            deploymentTargets: .iOS("26.0"),
            sources: .paths([
                .relativeToCurrentFile("Testing/Tests/**"),
                .relativeToRoot("Project/Features/TestSupport/Presentation/MockAnalyticsUseCase.swift")
            ]),
            dependencies: [
                .target(name: "HydrationReminderImplement"),
                .target(name: "HydrationReminderInterface"),
                .target(name: "HydrationReminderModel"),
                .target(name: "HydrationReminderTesting"),
                .project(
                    target: "MulimiAnalytics",
                    path: .relativeToRoot("Project/Core/Analytics")
                ),
                .project(
                    target: "Localization",
                    path: .relativeToRoot("Project/Shared/Localization")
                )
            ]
        )
    ]
)
