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
            name: "HydrationReminderDomainImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).DomainImplement",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/Domain/Sources/**"],
            dependencies: [
                .target(name: "HydrationReminderInterface"),
                .target(name: "HydrationReminderModel")
            ]
        ),
        .target(
            name: "HydrationReminderDataImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).DataImplement",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/Data/Sources/**"],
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
                )
            ]
        ),
        .target(
            name: "HydrationReminderPresentation",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Presentation",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/Presentation/Sources/**"],
            dependencies: [
                .target(name: "HydrationReminderInterface"),
                .target(name: "HydrationReminderModel"),
                .project(
                    target: "MulimiAnalytics",
                    path: .relativeToRoot("Project/Core/Analytics")
                ),
                .project(
                    target: "Localization",
                    path: .relativeToRoot("Project/Shared/Localization")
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
            name: "HydrationReminderDomainImplementTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleId).Domain.Tests",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Tests/Domain/**"],
            dependencies: [
                .target(name: "HydrationReminderDomainImplement"),
                .target(name: "HydrationReminderInterface"),
                .target(name: "HydrationReminderModel")
            ]
        ),
        .target(
            name: "HydrationReminderDataImplementTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleId).Data.Tests",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Tests/Data/**"],
            dependencies: [
                .target(name: "HydrationReminderDataImplement"),
                .target(name: "HydrationReminderModel")
            ]
        ),
        .target(
            name: "HydrationReminderPresentationTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleId).Presentation.Tests",
            deploymentTargets: .iOS("26.0"),
            sources: .paths([
                .relativeToCurrentFile("Testing/Tests/Presentation/**"),
                .relativeToRoot("Project/Features/TestSupport/Presentation/MockAnalyticsUseCase.swift")
            ]),
            dependencies: [
                .target(name: "HydrationReminderPresentation"),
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
