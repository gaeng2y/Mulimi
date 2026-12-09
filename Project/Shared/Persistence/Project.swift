//
//  Project.swift
//  Persistence
//
//  Created by Codex on 3/8/26.
//

import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater"

let project = Project(
    name: "Persistence",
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
            name: "PersistenceImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Persistence",
            deploymentTargets: .iOS("26.0"),
            sources: ["Implement/Sources/**"]
        ),
        .target(
            name: "PersistenceWatchImplement",
            destinations: [.appleWatch],
            product: .framework,
            bundleId: "\(bundleId).PersistenceWatch",
            deploymentTargets: .watchOS("26.0"),
            sources: ["Implement/Sources/**"]
        )
    ]
)
