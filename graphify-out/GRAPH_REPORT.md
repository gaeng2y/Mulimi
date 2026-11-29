# Graph Report - checkout  (2026-11-29)

## Corpus Check
- 436 files · ~261,008 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 25 file(s) not represented in the graph (top: .entitlements 6, .plist 5, (none) 4)

## Summary
- 4438 nodes · 11523 edges · 183 communities (156 shown, 27 thin omitted)
- Extraction: 82% EXTRACTED · 18% INFERRED · 0% AMBIGUOUS · INFERRED: 2076 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `d89089ba`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- HydrationRoutineAdherenceInsight
- MockSignInUseCase
- WatchHydrationUndoTests.swift
- Foundation
- HydrationRoutine
- UserPreferencesRepository
- HealthKitUseCaseImpl
- MockUserPreferencesUseCase
- DrinkWaterView
- HydrationRecordListViewModel
- HydrationGoalRecommendationViewModel
- Hydration Logging
- HydrationStarterPlanViewModel
- HydrationChallenge
- DrinkWaterViewModel
- .drinkWater
- HydrationChallengeKind
- HealthKitPermissionViewModel
- MockRoutineRepository
- WatchHydrationViewModel
- UndoQuantityStore
- BodyProfile
- HydrationStarterPlan
- MockDrinkWaterRepository
- .tr
- RoutineUseCase
- SpyRoutineUseCase
- RoutineRecommendationUseCaseImpl
- ContentView
- HydrationProgressUseCaseImpl
- SwiftUI
- HydrationReminderPermissionViewModel
- SignInUseCaseImpl
- ProfileView
- RecordCalendarView
- AppReviewRequestState
- HydrationProgressSnapshot
- RoutineRepositoryImpl
- SheetRouting
- String
- preview
- RoutineNotificationAuthorizationStatus
- WatchHydrationEvent
- MockHydrationReminderRepository
- HydrationPresentation
- LiquidGlassSegmentStyle
- review
- RoutineDomain
- UserDefaults
- HydrationReminderAuthorizationStatus
- unit-tests
- HydrationReminderRepositoryImpl
- RoutineRecoveryReminderAction
- Color
- .makeHandler
- BodyProfileViewModel
- HydrationWriteResult
- 생성 프롬프트
- AnalyticsUseCase
- RoutineActionIntent
- SettingMenu
- DrinkWaterUseCase
- .resolve
- WatchHydrationSnapshot
- LogWaterAppIntent
- ProjectDescription
- Growth Scorecard
- ProfileRoutineViewModel
- Top 5
- MainIcon
- Test.swift
- #329 빠른 물 기록 가이드 제작·발행
- .assemble
- HydrationRecordWeekDayItem
- LogWaterAmountOption
- OnboardingView
- MockUserPreferencesRepository
- HydrationStarterPlanViewModelTests
- HydrationGoalRecommendationUseCaseImpl
- Growth Scorecard
- DrinkWaterEntry
- OnboardingViewModel
- HydrationReminderSlot
- #336 Watch 최근 기록 한 건 되돌리기
- HealthKitPermissionGateView
- AppleSignInCredential
- MockAppReviewRequestUseCase
- Xcode Cloud Release Build
- StartTimerIntent
- .recordWater
- AppDelegate
- AuthTokens
- lint.yml
- BodyProfileAvailability
- Hashable
- check-ui-boundaries.py
- Security And Privacy Operations
- AccountDomain
- DrinkWaterHealthKitDataSource
- LiquidGlassSegmentedControl
- ChallengeViewModel
- AppTab
- ChallengeUseCaseImpl
- HealthKitAuthorizationStatus
- HydrationEvent
- Error
- .makeRootView
- HydrationServingPreset
- Generation prompts
- ConfigurationAppIntent
- MockUserPreferencesUseCase
- 선별한 에이전트 절차 검증
- HydrationChallengeBadgeHistory
- HydrationNextActionGuideUseCase
- #358 하네스 문서와 운영 구조도 최신화
- WatchHydrationUseCaseImpl
- .weeklyInsightCalculatesRoutineRatesAndMissPattern
- .track
- MockError
- .makeViewModel
- DIEnvironment
- CaseIterable
- #356 디자인 시스템 계층 분리
- WaterWaveView
- ContentState
- 아이폰에서 물 마시기 기록을 쉽게: 위젯·애플워치·단축어 설정법
- 프로젝트 전체 구조와 의존성
- StackRouting
- NextStep
- WaterDropShaders.metal
- DIContainer
- HydrationNextActionGuide
- #320 — 7일 스타터 플랜 제품 적용
- Docs Index
- HydrationReminderUseCase
- PersonalizedChallengeUseCaseImpl
- GlareCircleView
- .tr
- Accessibility and Dynamic Type Audit
- HealthKitRepository
- HydrationGoalRecommendationUseCase
- ci_post_clone.sh
- L10n
- GoalAlignment
- .infoPlistExtension
- PostHogAnalyticsRepository.swift
- check-architecture.sh
- MulimiUISystemTests
- lint.sh
- lint-fix.sh
- .makeComebackViewModel
- Tuist Builds·Xcode Cache·Module Cache 연결
- Challenge State Model
- Tuist Builds와 캐시
- AuthProvider
- View
- DesignTokens
- Generation — Mulimi Water Glass v2
- WaterDropGlareEffectModifier
- MockUserPreferencesUseCaseForTesting
- #321 수분 알림 바로 기록
- WatchDataConstants.swift
- DataAssembly.swift
- DrinkWaterWidgetEntryView
- .guideCombinesRemainingServingAndNextRoutine
- #371 물 마시기 화면 검증
- Equatable
- Layer Responsibilities
- NavigationPresentationStyle
- HealthKitDataSourceImpl
- #360 Tuist Previews 적용
- MockHydrationProgressUseCase
- DrinkWaterLockScreenWidgetEntryView
- TokenProperty
- Tuist Previews
- HydrationProgressUseCase
- LogWaterAppShortcuts
- SettingsViewModel
- HydrationReminderActionResult
- .swiftlint.yml
- .resolve
- .assemble

## God Nodes (most connected - your core abstractions)
1. `HydrationDomain` - 118 edges
2. `HydrationInsightViewModel` - 102 edges
3. `HydrationRoutine` - 102 edges
4. `AccountDomain` - 100 edges
5. `DrinkWaterViewModel` - 85 edges
6. `RoutineDomain` - 77 edges
7. `HydrationEvent` - 75 edges
8. `ProfileRoutineViewModel` - 75 edges
9. `MulimiAnalytics` - 73 edges
10. `MockUserPreferencesUseCase` - 71 edges

## Surprising Connections (you probably didn't know these)
- `AI Review Automation Contract` --semantically_similar_to--> `Git Flow PR Filter`  [INFERRED] [semantically similar]
  Docs/delivery-workflow.md → .github/workflows/ai-pr-review.yml
- `Default Validation Sequence` --semantically_similar_to--> `CI Lint and Architecture Gate`  [INFERRED] [semantically similar]
  AGENTS.md → .github/workflows/lint.yml
- `Default Validation Sequence` --semantically_similar_to--> `Domain Data Presentation Test Matrix`  [INFERRED] [semantically similar]
  AGENTS.md → .github/workflows/pr-unit-tests.yml
- `4. 제어 센터·액션 버튼 기록` --references--> `LogWaterAppIntent`  [INFERRED]
  Docs/feature-discovery.md → Project/App/Sources/AppIntents/LogWaterAppIntent.swift
- `Engineer` --references--> `LogWaterAppIntent`  [INFERRED]
  Docs/feature-discovery.md → Project/App/Sources/AppIntents/LogWaterAppIntent.swift

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Delivery and Review Contract** — docs_delivery_workflow_git_flow_delivery, _github_pull_request_template_pull_request_template, _github_workflows_ai_pr_review_git_flow_pr_filter [EXTRACTED 1.00]
- **Exec Plan Lifecycle** — docs_exec_plans_active_readme_active_exec_plans, docs_exec_plans_active_readme_active_plan_lifecycle, docs_exec_plans_completed_readme_completion_archive [EXTRACTED 1.00]
- **Hydration Logging Reminder Routine and Challenge Habit Loop** — docs_product_specs_hydration_logging_multi_surface_consistency, docs_product_specs_hydration_reminder_priming_daily_nudge_schedule, docs_product_specs_routine_notifications_transactional_schedule_commit, docs_personalized_challenge_strategy_recommendation_candidates, docs_product_specs_challenge_insight_routine_adherence_insight [INFERRED 0.85]
- **Repository Validation Pipeline** — docs_quality_gates_validation_baseline, docs_skills_lint_fix_loop_automated_lint_fix_loop, docs_skills_xcode_build_test_validation_order, docs_xcode_cloud_release_build_release_build_workflow [INFERRED 0.85]
- **Analytics Contract Measurement and Experiment Lifecycle** — docs_product_specs_analytics_events_event_contract, docs_product_specs_analytics_operations_core_funnel, docs_product_specs_onboarding_healthkit_conversion_experiments_baseline_conversion_funnel, docs_product_specs_sign_in_onboarding_healthkit_permission_recovery [INFERRED 0.95]
- **Architecture Guardrail Pipeline** — agents_default_validation, _github_workflows_lint_ci_architecture_gate, _swiftlint_swiftlint_configuration, architecture_dependency_direction [INFERRED 0.95]
- **Canonical Health Data Boundary** — docs_reliability_recovery_healthkit_source_of_truth, docs_security_privacy_health_data_minimization, docs_skills_healthkit_flow_healthkit_data_flow, readme_current_storage_strategy [INFERRED 0.95]
- **Cross-Target Hydration Policy** — docs_reliability_recovery_shared_hydration_rules, docs_skills_widget_watch_integration_cross_target_hydration_consistency, docs_skills_healthkit_flow_storage_policy, readme_current_storage_strategy [INFERRED 0.95]
- **Documentation Harness and Execution Lifecycle** — docs_harness_engineering_documentation_ssot_map, docs_index_document_maintenance_rule, docs_product_specs_index_spec_update_rule, docs_exec_plans_template_exec_plan_lifecycle, docs_exec_plans_tech_debt_tracker_documentation_role_debt [INFERRED 0.95]

## Communities (183 total, 27 thin omitted)

### Community 0 - "HydrationRoutineAdherenceInsight"
Cohesion: 0.07
Nodes (25): MockHydrationRoutineAdherenceUseCase, MockHydrationRoutineAdherenceUseCaseForTesting, HydrationRoutineSchedule, HydrationRoutineAdherenceEvent, HydrationRoutineAdherenceInsight, .adherenceRate, .bestRoutine, .bestTimeSlot (+17 more)

### Community 1 - "MockSignInUseCase"
Cohesion: 0.07
Nodes (12): MockSignInUseCase, RootView, .body, UserCredential, SignInUseCase, SignInView, .body, AuthenticationViewModel (+4 more)

### Community 2 - "WatchHydrationUndoTests.swift"
Cohesion: 0.25
Nodes (8): HealthKit, MulimiHealthKit, OSLog, WatchReadRecoveryClock, Synchronization, WatchHydrationData, WatchHydrationDomain, WatchHydrationPresentation

### Community 3 - "Foundation"
Cohesion: 0.07
Nodes (6): Foundation, FoundationModels, HydrationData, HydrationDomain, HydrationReminderData, Testing

### Community 4 - "HydrationRoutine"
Cohesion: 0.06
Nodes (8): MockRoutineUseCase, MockRoutineUseCaseForTesting, StarterPlanRoutineStub, UUID, HydrationRoutine, .timeText, .weekdayText, HydrationEventModel

### Community 5 - "UserPreferencesRepository"
Cohesion: 0.11
Nodes (5): UserPreferencesDataSource, UserPreferencesDataSourceImpl, Constants, UserPreferencesRepositoryImpl, UserPreferencesRepository

### Community 6 - "HealthKitUseCaseImpl"
Cohesion: 0.09
Nodes (9): HydrationRecord, HealthKitUseCaseImpl, .authorisationStatus, HealthKitUseCaseTests, HydrationRecordRow, .body, .dateString, MockHealthKitRepository (+1 more)

### Community 7 - "MockUserPreferencesUseCase"
Cohesion: 0.16
Nodes (5): NoOpWidgetTimelineReloader, DrinkWaterViewModelTests, SpyWidgetTimelineReloader, StubHydrationNextActionGuideUseCase, MockUserPreferencesUseCase

### Community 8 - "DrinkWaterView"
Cohesion: 0.06
Nodes (30): #350 조회 실패 화면, DrinkWaterView, AppReviewRequestTaskID, .canManageRecords, .comebackBanner, .hydrationBanners, .isAppReviewRequestBlocked, .isComebackBannerVisible (+22 more)

### Community 9 - "HydrationRecordListViewModel"
Cohesion: 0.06
Nodes (17): HydrationRecordListView, .body, RowListView, .body, .body, .recordListSection, .yearMonthPickerSheet, HydrationRecordListViewModel (+9 more)

### Community 10 - "HydrationGoalRecommendationViewModel"
Cohesion: 0.20
Nodes (8): DailyLimitSettingView, .body, HydrationGoalRecommendationViewModel, .entryDescription, EntryDestination, bodyProfileSetting, dailyLimitSetting, GoalAlignmentThreshold

### Community 11 - "Hydration Logging"
Cohesion: 0.09
Nodes (31): PostHog Analytics Consolidation, Documentation SSOT Map, Docs Index, Personalized Challenge Strategy, Personalized Challenge Recommendation Candidates, Challenge Recommendation Tier Rules, Analytics Events, Analytics Event Catalog (+23 more)

### Community 12 - "HydrationStarterPlanViewModel"
Cohesion: 0.16
Nodes (8): HydrationStarterPlanView, .body, .checklist, HydrationReadFailureView, .body, HydrationStarterPlanViewModel, .completedStepCount, .isAvailable

### Community 13 - "HydrationChallenge"
Cohesion: 0.08
Nodes (6): HydrationChallenge, .id, ChallengeCard, .accentColor, .cardBackground, ChallengeCardModel

### Community 14 - "DrinkWaterViewModel"
Cohesion: 0.07
Nodes (21): .body, .recordControl, CustomHydrationAmountValidation, empty, invalid, overLimit, valid, DrinkWaterViewModel (+13 more)

### Community 15 - ".drinkWater"
Cohesion: 0.17
Nodes (6): ReadRecoveryGoal, ReadRecoveryRepository, WatchHydrationReadRecoveryTests, ResetClock, .date, WatchHydrationResetTests

### Community 16 - "HydrationChallengeKind"
Cohesion: 0.09
Nodes (29): HydrationChallengeKind, goalAchievement30, .id, .resetPolicy, .stateType, streak7, weeklyAchievement80, HydrationChallengeResetPolicy (+21 more)

### Community 17 - "HealthKitPermissionViewModel"
Cohesion: 0.16
Nodes (6): HealthKitPermissionViewModel, .defaultErrorMessage, .deniedMessage, HealthKitPermissionViewModelTests, MockHealthKitUseCase, .authorisationStatus

### Community 18 - "MockRoutineRepository"
Cohesion: 0.13
Nodes (5): PersonalizedChallengeUseCaseTests, RoutineUseCaseImpl, RoutineRecommendationUseCaseTests, RoutineUseCaseTests, MockRoutineRepository

### Community 19 - "WatchHydrationViewModel"
Cohesion: 0.12
Nodes (12): WatchHydrationResetConfirmation, WatchResetConfirmationView, .body, .dateText, WatchHydrationViewModel, .canDrinkWater, .canRequestReset, .hasCurrentSnapshot (+4 more)

### Community 20 - "UndoQuantityStore"
Cohesion: 0.09
Nodes (7): UndoGate, .isWaiting, UndoHealthStore, State, UndoQuantityStore, State, WatchHydrationUndoTests

### Community 21 - "BodyProfile"
Cohesion: 0.06
Nodes (10): MockHealthKitUseCase, MockHealthKitUseCaseForTesting, BodyProfile, .isComplete, .isEmpty, BodyProfileSource, healthKit, manual (+2 more)

### Community 22 - "HydrationStarterPlan"
Cohesion: 0.09
Nodes (11): PreviewStarterPlanRepository, HydrationStarterPlanRepositoryImpl, HydrationStarterPlanRepositoryTests, HydrationQuickRecordingMethod, shortcuts, watch, widget, HydrationStarterPlan (+3 more)

### Community 23 - "MockDrinkWaterRepository"
Cohesion: 0.10
Nodes (6): DrinkWaterUseCaseImpl, .currentWaterIntakeML, DrinkWaterUseCaseTests, ReminderLoggingTests, MockDrinkWaterRepository, .currentWaterIntakeML

### Community 24 - ".tr"
Cohesion: 0.14
Nodes (18): WatchL10n, WatchMetricRow, .body, WatchNavigationCard, .body, WatchProgressBar, .body, WatchReadFailureView (+10 more)

### Community 25 - "RoutineUseCase"
Cohesion: 0.13
Nodes (4): DrinkWaterRepository, HydrationNextActionGuideUseCaseImpl, HydrationRoutineAdherenceUseCaseImpl, RoutineUseCase

### Community 26 - "SpyRoutineUseCase"
Cohesion: 0.09
Nodes (6): ProfileRoutineViewModelTests, SpyDrinkWaterUseCase, .currentWaterIntakeML, SpyRoutineRecommendationUseCase, SpyRoutineUseCase, SpyUserPreferencesUseCase

### Community 27 - "RoutineRecommendationUseCaseImpl"
Cohesion: 0.06
Nodes (27): MockRoutineRecommendationUseCase, MockRoutineRecommendationUseCaseForTesting, .localeWeekday, .nextActionSchedule, RoutineWeekday, .displayOrder, friday, .id (+19 more)

### Community 28 - "ContentView"
Cohesion: 0.13
Nodes (15): AppCoordinator, AppRoute, hydrationLogging, hydrationStarterPlan, .id, .presentationStyle, profileRoutineAction, NavigationRoute (+7 more)

### Community 29 - "HydrationProgressUseCaseImpl"
Cohesion: 0.18
Nodes (3): HydrationProgressUseCaseImpl, StreakProgress, HydrationProgressUseCaseTests

### Community 30 - "SwiftUI"
Cohesion: 0.07
Nodes (15): AlarmKit, AppIntents, Charts, CryptoKit, DesignSystemFoundation, Localization, MulimiUISystem, HydrationPresentationShaderBundleToken (+7 more)

### Community 31 - "HydrationReminderPermissionViewModel"
Cohesion: 0.11
Nodes (10): HydrationReminderPermissionGateView, .allowButtonLabel, .benefitCard, .body, .headerSection, .primingView, HydrationReminderPermissionViewModel, Constant (+2 more)

### Community 32 - "SignInUseCaseImpl"
Cohesion: 0.14
Nodes (5): SignInUseCaseImpl, .isAuthenticated, SignInUseCaseTests, MockAuthenticationRepository, .isAuthenticated

### Community 33 - "ProfileView"
Cohesion: 0.27
Nodes (5): ProfileView, .body, .goalRecommendationCard, .goalRecommendationRoute, .routineCard

### Community 34 - "RecordCalendarView"
Cohesion: 0.05
Nodes (41): CalendarDayView, .accessibilityLabel, .backgroundColor, .body, .borderColor, .dayNumber, .progressLevel, .progressPercentage (+33 more)

### Community 35 - "AppReviewRequestState"
Cohesion: 0.06
Nodes (14): AppReviewRequestStorageDataSource, AppReviewRequestStorageDataSourceImpl, AppReviewRequestRepositoryImpl, AppReviewRequestStorageDataSourceTests, AppReviewRequestState, AppReviewRequestRepository, AppReviewRequestUseCase, NoOpAppReviewRequestUseCase (+6 more)

### Community 36 - "HydrationProgressSnapshot"
Cohesion: 0.10
Nodes (6): MockHydrationProgressUseCase, MockHydrationProgressUseCaseForTesting, HydrationProgressSnapshot, HydrationInsightViewModelTests, SpyRoutineUseCase, MockHydrationRoutineAdherenceUseCase

### Community 37 - "RoutineRepositoryImpl"
Cohesion: 0.12
Nodes (10): AppleSignInDataSourceImpl, ReadRecoveryClock, InsightRecoveryClock, RoutineNotificationDataSource, RoutineStorageDataSource, RoutineStorageDataSourceImpl, RoutineRepositoryImpl, RoutineRepositoryImplTests (+2 more)

### Community 38 - "SheetRouting"
Cohesion: 0.13
Nodes (3): DeepLinkHandling, FullScreenRouting, SheetRouting

### Community 39 - "String"
Cohesion: 0.13
Nodes (10): .postHogValue, AnalyticsParameterName, AnalyticsParameterValue, bool, double, int, string, ProductAnalyticsEvent (+2 more)

### Community 40 - "preview"
Cohesion: 0.07
Nodes (29): concurrency, cancel-in-progress, group, AQUA_GITHUB_TOKEN, GITHUB_TOKEN, TEAM_ID, jobs, preview (+21 more)

### Community 41 - "RoutineNotificationAuthorizationStatus"
Cohesion: 0.10
Nodes (5): RoutineNotificationAuthorizationStatus, authorized, denied, notDetermined, RoutineRepository

### Community 42 - "WatchHydrationEvent"
Cohesion: 0.09
Nodes (8): HydrationWriteFailureReason, invalidObjectType, permissionDenied, systemError, WatchHydrationHealthKitDataSource, WatchHydrationLocalDataSource, WatchHydrationRepositoryImpl, WatchHydrationEvent

### Community 43 - "MockHydrationReminderRepository"
Cohesion: 0.10
Nodes (4): HydrationReminderRepository, HydrationReminderUseCaseImpl, HydrationReminderUseCaseTests, MockHydrationReminderRepository

### Community 44 - "HydrationPresentation"
Cohesion: 0.10
Nodes (10): AccountPresentation, ChallengePresentation, DependencyInjection, HydrationPresentation, HydrationReminderDomain, HydrationReminderPresentation, MulimiNavigation, PreviewAssembly (+2 more)

### Community 45 - "LiquidGlassSegmentStyle"
Cohesion: 0.08
Nodes (16): LiquidGlassSegmentStyle, .activeBackground, .activeBorder, .activeShadow, .animation, .borderWidth, .containerBackground, .containerBorder (+8 more)

### Community 46 - "review"
Cohesion: 0.07
Nodes (27): concurrency, cancel-in-progress, group, MAX_REVIEW_DIFF_CHARS, OPENAI_API_KEY, OPENAI_REVIEW_MODEL, jobs, review (+19 more)

### Community 47 - "RoutineDomain"
Cohesion: 0.13
Nodes (4): ChallengeDomain, MulimiAnalytics, Observation, RoutineDomain

### Community 48 - "UserDefaults"
Cohesion: 0.08
Nodes (12): SyncedValueStoring, UbiquitousMirroredStore, HydrationComebackRepositoryImpl, HydrationComebackRepositoryTests, UserDefaults, .appGroup, .dailyLimit, .glassesOfToday (+4 more)

### Community 49 - "HydrationReminderAuthorizationStatus"
Cohesion: 0.07
Nodes (9): MockHydrationReminderUseCase, MockHydrationReminderUseCaseForTesting, HydrationReminderAuthorizationStatus, authorized, denied, notDetermined, HydrationReminderAnalyticsParameterName, .analyticsValue (+1 more)

### Community 50 - "unit-tests"
Cohesion: 0.07
Nodes (29): concurrency, cancel-in-progress, group, AQUA_GITHUB_TOKEN, GITHUB_TOKEN, IOS_SIMULATOR_DESTINATION, TEAM_ID, TUIST_MULIMI_CLOUD_ENABLED (+21 more)

### Community 51 - "HydrationReminderRepositoryImpl"
Cohesion: 0.11
Nodes (9): HydrationReminderNotificationDataSource, HydrationReminderStorageDataSource, HydrationReminderStorageDataSourceImpl, HydrationReminderRepositoryImpl, HydrationReminderRepositoryImplTests, SpyHydrationReminderNotificationDataSource, SpyHydrationReminderStorageDataSource, TestError (+1 more)

### Community 52 - "RoutineRecoveryReminderAction"
Cohesion: 0.13
Nodes (12): HydrationInsightEmptyAction, dailyGoal, record, routine, HydrationWeeklyCoachingAction, dailyGoal, none, routine (+4 more)

### Community 53 - "Color"
Cohesion: 0.11
Nodes (18): ChallengeBadge, .body, .body, ChallengeHistoryCard, .accentColor, .body, .cardBackground, ChallengeInfoRow (+10 more)

### Community 55 - "BodyProfileViewModel"
Cohesion: 0.10
Nodes (14): MockBodyProfileUseCase, BodyProfileSnapshot, BodyProfileUseCase, MockBodyProfileUseCaseForDomain, BodyProfileViewModel, .availabilityState, .heightSourceText, .helperText (+6 more)

### Community 56 - "HydrationWriteResult"
Cohesion: 0.11
Nodes (7): .analyticsFailureReason, HydrationWriteResult, failure, .failureReason, .isSuccess, success, .analyticsFailureReason

### Community 57 - "생성 프롬프트"
Cohesion: 0.17
Nodes (10): 검색 결과 안전 영역 보정, 검색 결과 최초 생성, 생성 프롬프트, 헤더 안전 영역 보정, 헤더 최초 생성, App Store 헤더·검색 결과 에셋, Apple 공식 근거, 디자인 근거와 원본 (+2 more)

### Community 58 - "AnalyticsUseCase"
Cohesion: 0.08
Nodes (11): AnalyticsUseCase, NoOpAnalyticsUseCase, AppInfoProviding, BundleAppInfoProvider, .appBuildNumber, .appVersion, SystemWidgetTimelineReloader, WidgetTimelineReloading (+3 more)

### Community 59 - "RoutineActionIntent"
Cohesion: 0.13
Nodes (16): .id, ChallengeSectionHeader, .body, ChallengeView, .body, .challengeContent, .completedCategorySection, .emptyCardBackground (+8 more)

### Community 60 - "SettingMenu"
Cohesion: 0.25
Nodes (7): SettingMenu, bodyProfile, dailyLimit, .id, mainIcon, withdrawal, SettingDetailView

### Community 61 - "DrinkWaterUseCase"
Cohesion: 0.11
Nodes (5): DrinkWaterUseCase, HydrationReminderLogResult, failed, goalExceeded, saved

### Community 62 - ".resolve"
Cohesion: 0.22
Nodes (5): DrinkWaterApp, .body, MulimiWatchApp, .body, WatchDependencyInjection

### Community 63 - "WatchHydrationSnapshot"
Cohesion: 0.08
Nodes (14): WatchHydrationMutationResult, WatchHydrationSnapshot, .eventCount, .isGoalReached, .lastDrinkDate, .progress, .remainingML, WatchHydrationUseCase (+6 more)

### Community 64 - "LogWaterAppIntent"
Cohesion: 0.16
Nodes (4): LogWaterAppIntent, Constant, FailureReason, .resolvedVolumeML

### Community 65 - "ProjectDescription"
Cohesion: 0.20
Nodes (3): PackageDescription, ProjectDescription, ProjectDescriptionHelpers

### Community 66 - "Growth Scorecard"
Cohesion: 0.13
Nodes (4): PostHogAnalyticsRepository, AnalyticsRepository, NoOpAnalyticsRepository, AnalyticsUseCaseImpl

### Community 67 - "ProfileRoutineViewModel"
Cohesion: 0.06
Nodes (29): .body, RoutineEditorView, .body, .weekdayGrid, ProfileRoutineViewModel, .activeRoutineCount, .canSaveDraft, .displayedRoutines (+21 more)

### Community 68 - "Top 5"
Cohesion: 0.14
Nodes (13): 1. 로그인 없이 시작, 2. 7일 스타터 플랜, 3. 알림 바로 기록, 4. 제어 센터·액션 버튼 기록, 5. 컴백 모드, Candidate Ideas, Decision, Engineer (+5 more)

### Community 69 - "MainIcon"
Cohesion: 0.10
Nodes (12): MainIcon, cloud, .`default`, drop, heart, .id, .description, .displayName (+4 more)

### Community 70 - "Test.swift"
Cohesion: 0.18
Nodes (8): ConfigurationAppIntent, .smiley, .starEyes, Provider, SimpleEntry, .body, TestEntryView, .body

### Community 71 - "#329 빠른 물 기록 가이드 제작·발행"
Cohesion: 0.11
Nodes (18): #329 빠른 물 기록 가이드 제작·발행, Capture Assets, Community Draft, Completion Notes, Constraints, Context, Device Verification, First-Use Check (+10 more)

### Community 72 - ".assemble"
Cohesion: 0.11
Nodes (10): #362 회원 탈퇴 삭제·보존 범위 검증, 결과, 단위 테스트, 미검증, 전제, 조작 순서, 환경, RoutineAlarmMetadata (+2 more)

### Community 73 - "HydrationRecordWeekDayItem"
Cohesion: 0.15
Nodes (12): .hasLoadedRecords, .selectedPeriodRangeText, .weekDayItems, HydrationRecordPeriod, .id, month, .title, today (+4 more)

### Community 74 - "LogWaterAmountOption"
Cohesion: 0.20
Nodes (8): LogWaterAmountOption, bottle, custom, glass, .presetID, .servingType, tumbler, .volumeML

### Community 75 - "OnboardingView"
Cohesion: 0.14
Nodes (10): OnboardingPage, OnboardingView, .backgroundGradient, .body, .footer, .footerActions, .header, .nextButton (+2 more)

### Community 76 - "MockUserPreferencesRepository"
Cohesion: 0.16
Nodes (3): UserPreferencesUseCaseImpl, UserPreferencesUseCaseTests, MockUserPreferencesRepository

### Community 78 - "HydrationGoalRecommendationUseCaseImpl"
Cohesion: 0.17
Nodes (5): HydrationGoalRecommendationRepository, HydrationGoalRecommendationUseCaseImpl, Constants, HydrationGoalRecommendationUseCaseTests, MockHydrationGoalRecommendationRepository

### Community 79 - "Growth Scorecard"
Cohesion: 0.12
Nodes (17): 72-Hour Audit, Before Release, Cadence And Ownership, Decision Rule, Deferred Scope, Experiment Record, Goal, Growth Scorecard (+9 more)

### Community 80 - "DrinkWaterEntry"
Cohesion: 0.16
Nodes (8): DrinkWaterEntry, .dailyLimitText, .isLimitReached, .mililiters, .nextActionSummaryText, .percentage, .progressFraction, DrinkWaterWidgetProvider

### Community 81 - "OnboardingViewModel"
Cohesion: 0.27
Nodes (4): OnboardingViewModel, .canGoBack, .isLastPage, OnboardingViewModelTests

### Community 82 - "HydrationReminderSlot"
Cohesion: 0.11
Nodes (9): HydrationReminderNotificationDataSourceImpl, Constant, .notificationCenter, HydrationReminderSlot, afternoon, evening, .hour, .minute (+1 more)

### Community 83 - "#336 Watch 최근 기록 한 건 되돌리기"
Cohesion: 0.20
Nodes (10): #336 Watch 최근 기록 한 건 되돌리기, Completion Notes, Constraints, Context, Goal, Non-Goals, Open Questions, Plan (+2 more)

### Community 84 - "HealthKitPermissionGateView"
Cohesion: 0.15
Nodes (13): HealthKitPermissionGateView, .accessCard, .descriptionText, .footnoteText, .headerColor, .headerSection, .headerSystemImage, .permissionView (+5 more)

### Community 85 - "AppleSignInCredential"
Cohesion: 0.20
Nodes (3): AuthenticationServices, AppleSignInCredential, AppleSignInDelegate

### Community 87 - "Xcode Cloud Release Build"
Cohesion: 0.17
Nodes (10): Generation and editing — Mulimi Drop v3, Original body layer prompt, Original face layer prompt, Original master prompt, Mulimi Drop — v3, 레이어, 배경과 외관, 앱 적용 (+2 more)

### Community 88 - "StartTimerIntent"
Cohesion: 0.13
Nodes (8): StartTimerIntent, TestControl, .body, Provider, Value, TimerConfiguration, LogWaterControl, .body

### Community 89 - ".recordWater"
Cohesion: 0.19
Nodes (3): HydrationReminderNotification, .category, HydrationReminderNotificationTests

### Community 91 - "AuthTokens"
Cohesion: 0.29
Nodes (3): AuthenticationNetworkDataSource, AuthenticationNetworkDataSourceImpl, AuthTokens

### Community 92 - "lint.yml"
Cohesion: 0.11
Nodes (18): concurrency, cancel-in-progress, group, jobs, lint, runs-on, steps, timeout-minutes (+10 more)

### Community 93 - "BodyProfileAvailability"
Cohesion: 0.08
Nodes (18): MockHydrationGoalRecommendationUseCase, BodyProfileAvailability, incomplete, needsPermission, noData, permissionDenied, ready, HydrationGoalRecommendationAvailability (+10 more)

### Community 94 - "Hashable"
Cohesion: 0.09
Nodes (16): FoundationModelsHydrationGoalRecommendationDataSource, Constants, GeneratedHydrationGoalRecommendation, HydrationGoalRecommendationDataSource, HydrationGoalRecommendationRepositoryImpl, HydrationGoalRecommendation, HydrationGoalRecommendationError, bodyProfileRequired (+8 more)

### Community 95 - "check-ui-boundaries.py"
Cohesion: 0.05
Nodes (16): calls(), check(), fields(), target_declarations(), tokens(), fix_icon_file_types(), UIBoundaryTests, PreviewTests (+8 more)

### Community 96 - "Security And Privacy Operations"
Cohesion: 0.08
Nodes (19): HealthKit Source of Truth, Reliability Recovery, Shared Hydration Rules, Analytics Allowlist, App Group and iCloud KVS Boundary, Apple Account Deletion Guidance, Apple App Privacy Details, Apple Credential Handling (+11 more)

### Community 97 - "AccountDomain"
Cohesion: 0.09
Nodes (4): AccountDomain, CoreGraphics, MulimiKeychain, MulimiPlatform

### Community 98 - "DrinkWaterHealthKitDataSource"
Cohesion: 0.07
Nodes (7): DrinkWaterDataSource, DrinkWaterHealthKitDataSource, .currentWaterIntakeML, DrinkWaterRepositoryImpl, .currentWaterIntakeML, ReminderHealthKitWriteTests, HealthKitSource

### Community 99 - "LiquidGlassSegmentedControl"
Cohesion: 0.26
Nodes (7): .categoryPicker, .categoryPicker, LiquidGlassSegment, .id, LiquidGlassSegmentedControl, .body, .style

### Community 100 - "ChallengeViewModel"
Cohesion: 0.08
Nodes (19): MockPersonalizedChallengeUseCase, HydrationChallengeRecommendationSource, recentRecords, routine, PersonalizedHydrationChallenge, .id, PersonalizedHydrationChallengeKind, consistencyDefender (+11 more)

### Community 101 - "AppTab"
Cohesion: 0.33
Nodes (6): AppTab, challenge, drink, history, insight, profile

### Community 102 - "ChallengeUseCaseImpl"
Cohesion: 0.19
Nodes (5): ChallengeUseCaseImpl, ChallengeEvaluation, ChallengeMergeResult, ChallengeUseCaseTests, MockChallengeRepository

### Community 103 - "HealthKitAuthorizationStatus"
Cohesion: 0.26
Nodes (6): HealthKitAuthorizationStatus, notDetermined, sharingAuthorized, sharingDenied, .analyticsValue, ProductAnalyticsEvent

### Community 104 - "HydrationEvent"
Cohesion: 0.08
Nodes (5): MockDrinkWaterUseCase, .currentWaterIntakeML, MockDrinkWaterUseCaseForTesting, .currentWaterIntakeML, HydrationEvent

### Community 105 - "Error"
Cohesion: 0.05
Nodes (33): HealthQuantityStoreError, incompleteQuery, internalError, invalidObjectType, permissionDenied, AuthenticationError, cancelled, invalidCredential (+25 more)

### Community 106 - ".makeRootView"
Cohesion: 0.16
Nodes (6): 실행·공유 경계, MulimiCloudKit, WatchDIContainer, WatchDailyGoalLocalDataSource, WatchDailyGoalUserDefaultsDataSource, WatchDailyGoalRepositoryImpl

### Community 107 - "HydrationServingPreset"
Cohesion: 0.20
Nodes (8): HydrationServing, .additionalPresets, HydrationServingPreset, bottle, .id, tumbler, .volumeML, .servingOptions

### Community 108 - "Generation prompts"
Cohesion: 0.18
Nodes (9): body, cheeks, face, Generation prompts, Master, Mulimi Liquid Glass 아이콘 — #339, v1, 미리보기와 확인, 사용 (+1 more)

### Community 109 - "ConfigurationAppIntent"
Cohesion: 0.18
Nodes (4): ConfigurationAppIntent, .description, .title, ConfigurationAppIntent

### Community 111 - "선별한 에이전트 절차 검증"
Cohesion: 0.40
Nodes (4): 독립적인 시나리오 검토, 선별한 에이전트 절차 검증, 실행하지 않은 검사와 한계, 실행한 검사

### Community 112 - "HydrationChallengeBadgeHistory"
Cohesion: 0.12
Nodes (7): MockChallengeUseCase, ChallengeStorageDataSource, ChallengeStorageDataSourceImpl, ChallengeRepositoryImpl, ChallengeStorageDataSourceTests, HydrationChallengeBadgeHistory, ChallengeRepository

### Community 113 - "HydrationNextActionGuideUseCase"
Cohesion: 0.18
Nodes (3): MockHydrationNextActionGuideUseCase, MockHydrationNextActionGuideUseCaseForTesting, HydrationNextActionGuideUseCase

### Community 114 - "#358 하네스 문서와 운영 구조도 최신화"
Cohesion: 0.17
Nodes (11): #358 하네스 문서와 운영 구조도 최신화, Completion Notes, Constraints, Context, Goal, Plan, Rollback, Validation (+3 more)

### Community 115 - "WatchHydrationUseCaseImpl"
Cohesion: 0.11
Nodes (4): WatchDailyGoalRepository, WatchHydrationRepository, WatchHydrationUseCaseImpl, UndoDailyGoalRepository

### Community 118 - "MockError"
Cohesion: 0.20
Nodes (9): MockError, .errorDescription, signInFailed, MockError, deleteFailed, .errorDescription, MockError, .errorDescription (+1 more)

### Community 120 - "DIEnvironment"
Cohesion: 0.33
Nodes (5): DIEnvironment, .current, preview, production, testing

### Community 121 - "CaseIterable"
Cohesion: 0.15
Nodes (12): ChallengeCategory, .id, inProgress, recommended, .systemImage, .title, HydrationInsightCategory, analysis (+4 more)

### Community 122 - "#356 디자인 시스템 계층 분리"
Cohesion: 0.18
Nodes (10): #356 디자인 시스템 계층 분리, Completion Notes, Constraints, Context, Decisions, Goal, Plan, Rollback (+2 more)

### Community 124 - "ContentState"
Cohesion: 0.36
Nodes (6): ActivityKit, TestAttributes, ContentState, .smiley, .starEyes, .preview

### Community 125 - "아이폰에서 물 마시기 기록을 쉽게: 위젯·애플워치·단축어 설정법"
Cohesion: 0.20
Nodes (10): Apple Watch에서 기록하기, Siri·단축어로 기록하기, Siri에게 말하기, 기록이 저장됐는지 확인하기, 내게 맞는 방법 고르기, 단축어 앱에서 실행, 설정하거나 기록하다 막혔다면, 아이폰에서 물 마시기 기록을 쉽게: 위젯·애플워치·단축어 설정법 (+2 more)

### Community 126 - "프로젝트 전체 구조와 의존성"
Cohesion: 0.15
Nodes (13): App · 조립 루트 — 8개, Core — 6개, Features — 18개, Shared — 6개, Tests — 17개, 검증과 갱신, 기능 간 직접 의존에서 주의할 점, 디렉터리와 소유권 (+5 more)

### Community 128 - "NextStep"
Cohesion: 0.40
Nodes (5): NextStep, chooseMethod, finish, recordWater, saveRoutine

### Community 129 - "WaterDropShaders.metal"
Cohesion: 0.43
Nodes (3): mulimiWaterDistortion(), mulimiWaterLighting(), mulimiWaveNoise()

### Community 130 - "DIContainer"
Cohesion: 0.14
Nodes (8): #350 HealthKit 조회 실패 복구, 검증 기록, 경계, 목적, 작업 순서, 추가 검증의 제한, DIContainer, .resolver

### Community 131 - "HydrationNextActionGuide"
Cohesion: 0.20
Nodes (10): HydrationNextActionGuide, Constants, .progress, HydrationNextActionGuideState, approachingRoutine, goalReached, needsGoal, readyToDrink (+2 more)

### Community 132 - "#320 — 7일 스타터 플랜 제품 적용"
Cohesion: 0.20
Nodes (9): #320 — 7일 스타터 플랜 제품 적용, Constraints And Decisions, Context, Goal, Implementation Notes (2026-09-14), Non-Goals, Plan, Rollback (+1 more)

### Community 133 - "Docs Index"
Cohesion: 0.10
Nodes (26): Tech Debt Tracker, Exec Plan Lifecycle, Exec Plan Template, Local GitHub Actions and Xcode Cloud Harness, Harness Engineering Structure, Profile Information Architecture, Profile Root, Settings Screen (+18 more)

### Community 135 - "PersonalizedChallengeUseCaseImpl"
Cohesion: 0.22
Nodes (6): HydrationChallengeTier, beginner, steady, stretch, PersonalizedChallengeUseCaseImpl, Constants

### Community 137 - ".tr"
Cohesion: 0.08
Nodes (30): .summaryCard, SummaryMetricView, .body, HydrationInsightViewModel, .canRecordRecoveryDrink, .chartUpperBound, .dailyGoalText, .emptyStateCTAs (+22 more)

### Community 138 - "Accessibility and Dynamic Type Audit"
Cohesion: 0.50
Nodes (4): Accessibility and Dynamic Type Audit, Dynamic Type Adaptation, Reduce Motion and Transparency Support, VoiceOver Semantics

### Community 139 - "HealthKitRepository"
Cohesion: 0.18
Nodes (3): HealthKitRepository, BodyProfileUseCaseImpl, BodyProfileUseCaseTests

### Community 144 - "GoalAlignment"
Cohesion: 0.40
Nodes (5): GoalAlignment, aboveGoal, aligned, belowGoal, unknown

### Community 152 - ".makeComebackViewModel"
Cohesion: 0.10
Nodes (7): HydrationComebackRepository, HydrationComebackMode, baseline, card, disabled, StubHydrationComebackRepository, MockAnalyticsUseCase

### Community 154 - "Tuist Builds·Xcode Cache·Module Cache 연결"
Cohesion: 0.20
Nodes (9): Completion Notes, Constraints, Context, Goal, Open Questions, Plan, Rollback, Tuist Builds·Xcode Cache·Module Cache 연결 (+1 more)

### Community 155 - "Challenge State Model"
Cohesion: 0.50
Nodes (4): Challenge Recalculation and Merge Cycle, Challenge State Model, Cumulative Challenge State, Recurring Challenge State

### Community 156 - "Tuist Builds와 캐시"
Cohesion: 0.20
Nodes (10): CI, GitHub Actions, Tuist Builds와 캐시, Xcode Cloud, 공식 근거, 로컬 준비, 문제 해결, 빌드 기록 확인 (+2 more)

### Community 157 - "AuthProvider"
Cohesion: 0.40
Nodes (4): AuthProvider, apple, google, kakao

### Community 158 - "View"
Cohesion: 0.07
Nodes (27): BodyProfileSettingView, .body, .healthSyncCard, .summaryCard, HydrationGoalRecommendationCard, .body, .content, BadgeView (+19 more)

### Community 159 - "DesignTokens"
Cohesion: 0.31
Nodes (7): DesignSystemFoundation — UISystem에서 사용, DesignTokens, Control, Motion, Palette, Spacing, Typography

### Community 160 - "Generation — Mulimi Water Glass v2"
Cohesion: 0.25
Nodes (6): droplet, Generation — Mulimi Water Glass v2, glass, Master, water, Mulimi — Water Glass v2

### Community 163 - "WaterDropGlareEffectModifier"
Cohesion: 0.20
Nodes (7): MulimiUISystem — 화면에서 사용, 공개 API, 디자인 시스템, 리소스와 플랫폼, 모듈과 의존 방향, 접근성과 검증, WaterDropGlareEffectModifier

### Community 166 - "#321 수분 알림 바로 기록"
Cohesion: 0.18
Nodes (11): #321 수분 알림 바로 기록, Completion Notes, Constraints, Context, Goal, Non-Goals, Open Questions, Plan (+3 more)

### Community 168 - "DataAssembly.swift"
Cohesion: 0.10
Nodes (9): AccountData, ChallengeData, MulimiAnalyticsData, DataAssembly, DomainAssembly, PresentationAssembly, TestingAssembly, RoutineData (+1 more)

### Community 169 - "DrinkWaterWidgetEntryView"
Cohesion: 0.11
Nodes (13): Test, TestBundle, .body, TestLiveActivity, .body, DrinkWaterWidget, .body, DrinkWaterWidgetEntryView (+5 more)

### Community 174 - "#371 물 마시기 화면 검증"
Cohesion: 0.33
Nodes (5): #371 물 마시기 화면 검증, 관찰 결과, 로컬 검사, 배너 디자인 후속 검증, 환경

### Community 175 - "Equatable"
Cohesion: 0.10
Nodes (23): ChallengeHistoryCardModel, HydrationServingOptionModel, .volumeText, HydrationInsightEmptyCTAModel, HydrationWeeklyReportMetric, RoutineAdherenceDisplayRow, RoutineAdherenceInsightMetric, ProfileRoutineView (+15 more)

### Community 177 - "Layer Responsibilities"
Cohesion: 0.06
Nodes (35): Local Validation Reporting, Mulimi Pull Request Template, PR Review Checklist, AI PR Review Workflow, Architecture Review Policy, Git Flow PR Filter, Textual Diff Selection, CI Lint and Architecture Gate (+27 more)

### Community 178 - "NavigationPresentationStyle"
Cohesion: 0.40
Nodes (4): NavigationPresentationStyle, fullScreenCover, push, sheet

### Community 179 - "HealthKitDataSourceImpl"
Cohesion: 0.06
Nodes (13): HealthKitQuantityStore, .isHealthDataAvailable, HealthQuantitySample, HealthQuantityStoring, HealthKitDataSource, HealthKitDataSourceImpl, .healthKitAuthorizationStatus, .isWaterSharingAuthorized (+5 more)

### Community 181 - "#360 Tuist Previews 적용"
Cohesion: 0.18
Nodes (10): #360 Tuist Previews 적용, Constraints, Context, Goal, Plan, Progress, Remaining Validation, Rollback (+2 more)

### Community 183 - "DrinkWaterLockScreenWidgetEntryView"
Cohesion: 0.20
Nodes (9): DrinkWaterLockScreenWidget, .body, DrinkWaterLockScreenWidgetEntryView, .accentColor, .body, .circularView, .hydrationContent, .inlineView (+1 more)

### Community 184 - "TokenProperty"
Cohesion: 0.07
Nodes (14): KeychainStore, KeychainStoring, AppleSignInDataSource, KeyChainDataSource, KeyChainDataSourceImpl, AuthenticationRepositoryImpl, .isAuthenticated, TokenProperty (+6 more)

### Community 186 - "Tuist Previews"
Cohesion: 0.22
Nodes (9): GitHub 연결과 CI, Preview 실행, Tuist Previews, 검증과 문제 해결, 로컬 빌드와 공유, 빌드 번호, 설정과 준비, 실행 조건 (+1 more)

### Community 192 - "LogWaterAppShortcuts"
Cohesion: 0.29
Nodes (3): LogWaterAppShortcuts, .appShortcuts, .shortcutTileColor

### Community 193 - "SettingsViewModel"
Cohesion: 0.11
Nodes (12): StaticAppInfoProvider, AppSession, MainIconSettingView, .body, .body, WithdrawalSettingView, .body, SettingsViewModel (+4 more)

### Community 194 - "HydrationReminderActionResult"
Cohesion: 0.25
Nodes (8): HydrationReminderActionResult, duplicate, failed, goalExceeded, permissionRequired, protectedDataUnavailable, saved, signInRequired

### Community 198 - ".swiftlint.yml"
Cohesion: 0.40
Nodes (4): excluded, included, only_rules, reporter

### Community 199 - ".resolve"
Cohesion: 0.43
Nodes (5): PreviewViews, .challenge, .drinkWater, .hydrationList, .profile

### Community 200 - ".assemble"
Cohesion: 0.11
Nodes (3): MockChallengeUseCaseForTesting, MockPersonalizedChallengeUseCaseForTesting, ChallengeUseCase

## Ambiguous Edges - Review These
- `HealthKit Source of Truth` → `CloudKit-Backed Hydration Store`  [AMBIGUOUS]
  Docs/swiftdata-cloudkit-sync.md · relation: conceptually_related_to
- `CloudKit-Backed Hydration Store` → `Current Storage Strategy`  [AMBIGUOUS]
  README.md · relation: conceptually_related_to

## Knowledge Gaps
- **479 isolated node(s):** `.resolver`, `production`, `preview`, `testing`, `.current` (+474 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1242 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **27 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `String` connect `String` to `HydrationRoutineAdherenceInsight`, `MockSignInUseCase`, `HydrationRoutine`, `UserPreferencesRepository`, `HealthKitUseCaseImpl`, `DrinkWaterView`, `HydrationRecordListViewModel`, `HydrationGoalRecommendationViewModel`, `HydrationStarterPlanViewModel`, `HydrationChallenge`, `DrinkWaterViewModel`, `.drinkWater`, `HydrationChallengeKind`, `HealthKitPermissionViewModel`, `WatchHydrationViewModel`, `UndoQuantityStore`, `BodyProfile`, `HydrationStarterPlan`, `MockDrinkWaterRepository`, `.tr`, `SpyRoutineUseCase`, `RoutineRecommendationUseCaseImpl`, `ContentView`, `HydrationProgressUseCaseImpl`, `HydrationReminderPermissionViewModel`, `ProfileView`, `RecordCalendarView`, `AppReviewRequestState`, `HydrationProgressSnapshot`, `UserDefaults`, `HydrationReminderAuthorizationStatus`, `RoutineRecoveryReminderAction`, `Color`, `BodyProfileViewModel`, `HydrationWriteResult`, `AnalyticsUseCase`, `RoutineActionIntent`, `SettingMenu`, `DrinkWaterUseCase`, `LogWaterAppIntent`, `Growth Scorecard`, `ProfileRoutineViewModel`, `MainIcon`, `.assemble`, `HydrationRecordWeekDayItem`, `LogWaterAmountOption`, `OnboardingView`, `DrinkWaterEntry`, `HydrationReminderSlot`, `HealthKitPermissionGateView`, `AppleSignInCredential`, `MockAppReviewRequestUseCase`, `StartTimerIntent`, `.recordWater`, `AuthTokens`, `Hashable`, `DrinkWaterHealthKitDataSource`, `LiquidGlassSegmentedControl`, `ChallengeViewModel`, `ChallengeUseCaseImpl`, `HealthKitAuthorizationStatus`, `HydrationEvent`, `Error`, `HydrationServingPreset`, `ConfigurationAppIntent`, `MockUserPreferencesUseCase`, `HydrationChallengeBadgeHistory`, `.track`, `MockError`, `CaseIterable`, `ContentState`, `HydrationNextActionGuide`, `PersonalizedChallengeUseCaseImpl`, `.tr`, `L10n`, `.infoPlistExtension`, `.makeComebackViewModel`, `View`, `MockUserPreferencesUseCaseForTesting`, `DrinkWaterWidgetEntryView`, `Equatable`, `HealthKitDataSourceImpl`, `TokenProperty`, `SettingsViewModel`, `HydrationReminderActionResult`?**
  _High betweenness centrality (0.245) - this node is a cross-community bridge._
- **Are the 23 inferred relationships involving `HydrationInsightViewModel` (e.g. with `.assemble()` and `.assemble()`) actually correct?**
  _`HydrationInsightViewModel` has 23 INFERRED edges - model-reasoned connections that need verification._
- **What connects `.resolver`, `production`, `preview` to the rest of the system?**
  _479 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `HydrationRoutineAdherenceInsight` be split into smaller, more focused modules?**
  _Cohesion score 0.0745637228979376 - nodes in this community are weakly interconnected._
- **Why does `Foundation` connect `Foundation` to `HydrationRoutineAdherenceInsight`, `MockSignInUseCase`, `WatchHydrationUndoTests.swift`, `HydrationNextActionGuide`, `UserPreferencesRepository`, `HealthKitUseCaseImpl`, `HydrationReminderUseCase`, `HealthKitRepository`, `HydrationGoalRecommendationUseCase`, `L10n`, `HydrationChallengeKind`, `PostHogAnalyticsRepository.swift`, `WatchHydrationViewModel`, `BodyProfile`, `HydrationStarterPlan`, `.makeComebackViewModel`, `RoutineUseCase`, `.tr`, `RoutineRecommendationUseCaseImpl`, `AuthProvider`, `SwiftUI`, `SignInUseCaseImpl`, `AppReviewRequestState`, `HydrationProgressSnapshot`, `SheetRouting`, `String`, `DataAssembly.swift`, `RoutineNotificationAuthorizationStatus`, `WatchHydrationEvent`, `MockHydrationReminderRepository`, `HydrationPresentation`, `RoutineDomain`, `UserDefaults`, `HydrationReminderAuthorizationStatus`, `HealthKitDataSourceImpl`, `BodyProfileViewModel`, `TokenProperty`, `AnalyticsUseCase`, `RoutineActionIntent`, `DrinkWaterUseCase`, `HydrationProgressUseCase`, `WatchHydrationSnapshot`, `MainIcon`, `.assemble`, `HydrationGoalRecommendationUseCaseImpl`, `HydrationReminderSlot`, `AppleSignInCredential`, `AuthTokens`, `BodyProfileAvailability`, `Hashable`, `AccountDomain`, `HealthKitAuthorizationStatus`, `HydrationEvent`, `Error`, `.makeRootView`, `HydrationServingPreset`, `HydrationChallengeBadgeHistory`, `WatchHydrationUseCaseImpl`, `DIEnvironment`?**
  _High betweenness centrality (0.086) - this node is a cross-community bridge._

### Low-confidence Hints
_AMBIGUOUS edges — the extractor was unsure. Verify before acting on these._

- **What is the exact relationship between `HealthKit Source of Truth` and `CloudKit-Backed Hydration Store`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._
- **What is the exact relationship between `CloudKit-Backed Hydration Store` and `Current Storage Strategy`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._