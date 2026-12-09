import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater.Core.Analytics"

let project = Project(
    name: "MulimiAnalytics",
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
            name: "MulimiAnalyticsImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Implement",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/Sources/**"],
            dependencies: [
                .target(name: "MulimiAnalyticsInterface"),
                .target(name: "MulimiAnalyticsModel"),
                .external(name: "PostHog")
            ],
            settings: .settings(
                base: [
                    "OTHER_LDFLAGS": .string("$(inherited) -ObjC")
                ]
            )
        ),
        .target(
            name: "MulimiAnalyticsModel",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Model",
            deploymentTargets: .iOS("26.0"),
            sources: ["Model/Sources/**"]
        ),
        .target(
            name: "MulimiAnalyticsInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Interface",
            deploymentTargets: .iOS("26.0"),
            sources: ["Interface/Sources/**"],
            dependencies: [
                .target(name: "MulimiAnalyticsModel")
            ]
        ),
        .target(
            name: "MulimiAnalyticsTesting",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Testing",
            deploymentTargets: .iOS("26.0"),
            sources: ["Testing/Sources/**"],
            dependencies: [
                .target(name: "MulimiAnalyticsInterface"),
                .target(name: "MulimiAnalyticsModel")
            ]
        )
    ]
)
