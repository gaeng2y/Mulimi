//
//  Project.swift
//  Config
//
//  Created by Kyeongmo Yang on 10/4/24.
//

import ProjectDescription
import ProjectDescriptionHelpers

let bundleId = "gaeng2y.DrinkWater"

let project = Project(
    name: "Mulimi App",
    organizationName: "gaeng2y",
    settings: .settings(
        base: [
            "APP_MARKETING_VERSION": .string(AppVersion.marketingVersion),
            "APP_BUILD_NUMBER": .string(AppVersion.buildNumber),
            "SWIFT_VERSION": .string("6.0")
        ],
        configurations: [
            .debug(name: "Debug", xcconfig: .relativeToRoot("XCConfig/Debug.xcconfig")),
            .release(
                name: "Release",
                settings: [
                    "DEBUG_INFORMATION_FORMAT": .string("dwarf-with-dsym"),
                    "ENABLE_USER_SCRIPT_SANDBOXING": .string("NO")
                ],
                xcconfig: .relativeToRoot("XCConfig/Release.xcconfig")
            )
        ]
    ),
    targets: [
        .target(
            name: "Mulimi",
            destinations: .iOS,
            product: .app,
            bundleId: bundleId,
            deploymentTargets: .iOS("26.0"),
            infoPlist: .file(path: .path("Supports/Info.plist")),
            sources: ["Sources/**"],
            resources: .resources([
                .glob(pattern: "Resources/**"),
                // Match contents so Tuist includes the package even without a registered .icon UTI on CI.
                .glob(pattern: .relativeToRoot("Images/AppIcon-339-v3/Mulimi-Drop.icon/**"))
            ]),
            entitlements: .file(
                path: .relativeToCurrentFile("Supports/Mulimi.entitlements")
            ),
            scripts: [
                .post(
                    script: """
                    if [ "$CONFIGURATION" != "Release" ]; then
                      exit 0
                    fi
                    if [ -z "$POSTHOG_CLI_API_KEY" ] || [ -z "$POSTHOG_CLI_PROJECT_ID" ]; then
                      echo "warning: PostHog dSYM upload skipped: CLI credentials are not configured."
                      exit 0
                    fi
                    "$SRCROOT/../../Tuist/.build/checkouts/posthog-ios/build-tools/upload-symbols.sh"
                    """,
                    name: "Upload PostHog dSYMs",
                    inputPaths: [
                        "$(DWARF_DSYM_FOLDER_PATH)/$(DWARF_DSYM_FILE_NAME)/Contents/Resources/DWARF/$(EXECUTABLE_NAME)"
                    ],
                    basedOnDependencyAnalysis: false
                )
            ],
            dependencies: [
                .project(target: "AccountImplement", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountInterface", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountModel", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "ChallengeImplement", path: .relativeToRoot("Project/Features/Challenge")),
                .project(
                    target: "DependencyInjectionImplement",
                    path: .relativeToRoot("Project/App/DependencyInjection")
                ),
                .project(target: "HydrationImplement", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationInterface", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration")),
                .project(
                    target: "HydrationReminderImplement",
                    path: .relativeToRoot("Project/Features/HydrationReminder")
                ),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .project(target: "MulimiAnalyticsInterface", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "MulimiAnalyticsModel", path: .relativeToRoot("Project/Core/Analytics")),
                .target(name: "MulimiNavigationImplement"),
                .target(name: "MulimiNavigationModel"),
                .target(name: "MulimiWatch"),
                .project(target: "RoutineImplement", path: .relativeToRoot("Project/Features/Routine")),
                .target(name: "WidgetExtension")
            ],
            settings: .settings(
                base: [
                    "ASSETCATALOG_COMPILER_APPICON_NAME": .string("Mulimi-Drop"),
                    "OTHER_LDFLAGS": .string("$(inherited) -ObjC")
                ]
            )
        ),
        .target(
            name: "WidgetExtension",
            destinations: .iOS,
            product: .appExtension,
            bundleId: "\(bundleId).WidgetExtension",
            deploymentTargets: .iOS("26.0"),
            infoPlist: .file(path: .relativeToRoot("Project/Widget/Resources/Info.plist")),
            sources: .paths([
                .relativeToRoot("Project/Widget/Sources/**"),
                .relativeToCurrentFile("Sources/AppIntents/LogWaterAppIntent.swift")
            ]),
            resources: .resources([.glob(pattern: .relativeToRoot("Project/Widget/Resources/Assets.xcassets"))]),
            entitlements: .file(
                path: .relativeToRoot("Supporting Files/WidgetExtension.entitlements")
            ),
            dependencies: [
                .project(target: "AccountInterface", path: .relativeToRoot("Project/Features/Account")),
                .project(target: "AccountModel", path: .relativeToRoot("Project/Features/Account")),
                .project(
                    target: "DependencyInjectionImplement",
                    path: .relativeToRoot("Project/App/DependencyInjection")
                ),
                .project(target: "HydrationInterface", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "HydrationModel", path: .relativeToRoot("Project/Features/Hydration")),
                .project(target: "LocalizationImplement", path: .relativeToRoot("Project/Shared/Localization")),
                .project(target: "MulimiAnalyticsInterface", path: .relativeToRoot("Project/Core/Analytics")),
                .project(target: "UtilsImplement", path: .relativeToRoot("Project/Shared/Utils"))
            ],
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
            )
        ),
        .target(
            name: "MulimiNavigationModel",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Navigation.Model",
            deploymentTargets: .iOS("26.0"),
            sources: ["Navigation/Model/Sources/**"],
            dependencies: [
                .project(target: "RoutineModel", path: .relativeToRoot("Project/Features/Routine"))
            ],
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
            )
        ),
        .target(
            name: "MulimiNavigationInterface",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Navigation.Interface",
            deploymentTargets: .iOS("26.0"),
            sources: ["Navigation/Interface/Sources/**"],
            dependencies: [
                .target(name: "MulimiNavigationModel")
            ],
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
            )
        ),
        .target(
            name: "MulimiNavigationImplement",
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundleId).Navigation",
            deploymentTargets: .iOS("26.0"),
            sources: ["Navigation/Implement/Sources/**"],
            dependencies: [
                .target(name: "MulimiNavigationInterface"),
                .target(name: "MulimiNavigationModel")
            ],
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
            )
        ),
        .target(
            name: "MulimiNavigationImplementTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundleId).Navigation.Tests",
            deploymentTargets: .iOS("26.0"),
            sources: ["Navigation/Testing/Tests/**"],
            dependencies: [
                .target(name: "MulimiNavigationImplement"),
                .target(name: "MulimiNavigationModel")
            ],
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
            )
        ),
        .target(
            name: "MulimiWatch",
            destinations: [.appleWatch],
            product: .app,
            bundleId: "\(bundleId).watchkitapp",
            deploymentTargets: .watchOS("26.0"),
            infoPlist: .file(path: .relativeToCurrentFile("Watch/Supports/Info.plist")),
            sources: ["Watch/Sources/App/**"],
            resources: ["Watch/Resources/**"],
            entitlements: .file(
                path: .relativeToCurrentFile("Watch/Supports/MulimiWatch.entitlements")
            ),
            dependencies: [
                .project(
                    target: "WatchDependencyInjectionImplement",
                    path: .relativeToRoot("Project/App/DependencyInjection")
                )
            ],
            settings: .settings(
                base: [
                    "APP_MARKETING_VERSION": .string(AppVersion.marketingVersion),
                    "APP_BUILD_NUMBER": .string(AppVersion.buildNumber),
                    "ASSETCATALOG_COMPILER_APPICON_NAME": .string("AppIcon"),
                    "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": .string(""),
                    "SWIFT_VERSION": .string("6.0")
                ],
                configurations: [
                    .debug(name: "Debug"),
                    .release(name: "Release")
                ]
            )
        )
    ]
)
