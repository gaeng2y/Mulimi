import AccountTesting
import Foundation
@testable import HydrationImplement
@testable import HydrationInterface
@testable import HydrationModel
import HydrationTesting
@testable import LocalizationImplement
@testable import MulimiAnalyticsModel
import MulimiAnalyticsTesting
@testable import MulimiPlatformImplement
@testable import MulimiPlatformInterface
@testable import RoutineInterface
import RoutineModel
import Testing

@Suite("DrinkWaterViewModel Tests")
struct DrinkWaterViewModelTests {
    @MainActor
    @Test("루틴 안내 조회에 실패해도 홈의 수분 기록을 읽고 재시도할 수 있다")
    func routineFailureDoesNotBlockIntake() async {
        let water = MockDrinkWaterUseCase()
        water.currentWaterIntakeMLValue = 500
        let guide = StubHydrationNextActionGuideUseCase()
        let model = DrinkWaterViewModel(
            waterUseCase: water,
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            nextActionGuideUseCase: guide,
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )
        guide.readError = .corruptedData
        await model.refreshState()
        #expect(model.hasRoutineReadError)
        #expect(!model.hasReadError)
        #expect(!model.isFirstRecordGuideActive)
        #expect(model.hasCurrentIntake)
        #expect(model.currentWaterIntakeML == 500)
        guide.readError = nil
        await model.refreshState()
        #expect(!model.hasRoutineReadError)
    }

    @MainActor
    @Test("초기화 시 legacy 마이그레이션과 초기 상태를 반영한다")
    func initializeState() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 500
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.mainIconValue = .heart
        userPreferencesUseCase.dailyWaterLimitValue = 1500

        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()

        #expect(waterUseCase.migrateLegacyDataIfNeededCallCount == 1)
        #expect(viewModel.drinkWaterCount == 2)
        #expect(viewModel.mainIcon == .heart)
        #expect(viewModel.dailyLimit == 1500)
        #expect(viewModel.currentWaterIntakeML == 500)
        #expect(viewModel.mililiters == L10n.tr("commonMilliliterFormat", 500))
        #expect(viewModel.isLimitReached == false)
    }

    @MainActor
    @Test("drinkWater는 제한 이하일 때 UseCase 상태를 갱신한다")
    func drinkWaterWithinLimit() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 0
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000

        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        await viewModel.drinkWater()

        #expect(viewModel.drinkWaterCount == 1)
        #expect(waterUseCase.drinkWaterCallCount == 1)
        #expect(viewModel.recordSuccessFeedbackMessage == L10n.tr("drinkWaterRecordSuccessFeedbackTitle"))
        #expect(viewModel.isRecording == false)
    }

    @MainActor
    @Test("성공 피드백은 명시적으로 정리할 수 있다")
    func clearRecordSuccessFeedback() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 0
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000

        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        await viewModel.drinkWater()
        viewModel.clearRecordSuccessFeedback()

        #expect(viewModel.recordSuccessFeedbackMessage == nil)
    }

    @MainActor
    @Test("기록 중에는 중복 기록을 차단한다")
    func drinkWaterBlocksDuplicateWhileRecording() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.shouldSuspendNextDrinkWater = true
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000

        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        let firstRecordTask = Task {
            await viewModel.drinkWater()
        }

        while waterUseCase.hasPendingDrinkWater == false {
            await Task.yield()
        }

        #expect(viewModel.isRecording)

        let didRecordSecondGlass = await viewModel.drinkWater()

        #expect(didRecordSecondGlass == false)
        #expect(waterUseCase.drinkWaterCallCount == 1)

        waterUseCase.resumeDrinkWater()
        let didRecordFirstGlass = await firstRecordTask.value

        #expect(didRecordFirstGlass)
        #expect(viewModel.isRecording == false)
        #expect(waterUseCase.drinkWaterCallCount == 1)
    }

    @MainActor
    @Test("drinkWater는 제한을 초과하면 동작하지 않는다")
    func drinkWaterOverLimit() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 1_000
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000

        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        await viewModel.drinkWater()

        #expect(viewModel.drinkWaterCount == 4)
        #expect(waterUseCase.drinkWaterCallCount == 0)
    }

    @MainActor
    @Test("한 잔과 직접 입력은 실제 양 없이 저장당 한 건만 기록한다")
    func successCounts() async {
        let analytics = MockAnalyticsUseCase()
        let preferences = MockUserPreferencesUseCase()
        preferences.dailyWaterLimitValue = 2_000
        let model = DrinkWaterViewModel(
            waterUseCase: MockDrinkWaterUseCase(),
            userPreferencesUseCase: preferences,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            analyticsUseCase: analytics
        )
        await model.loadInitialState()
        #expect(await model.drinkWater())
        #expect(await model.recordCustomAmount("330"))
        #expect(analytics.trackedEvents.map(\.name) == ["water_logged", "water_logged"])
        #expect(analytics.trackedEvents.map { $0.parameters["serving_type"] } == [.string("default_glass"), .string("custom")])
        #expect(analytics.trackedEvents.allSatisfy { $0.parameters.keys.sorted() == ["serving_type", "source"] })
    }

    @MainActor
    @Test("프리셋 기록은 지정한 ml 단위를 UseCase에 전달한다")
    func recordPresetVolume() async {
        let waterUseCase = MockDrinkWaterUseCase()
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000
        let analyticsUseCase = MockAnalyticsUseCase()
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            analyticsUseCase: analyticsUseCase
        )

        await viewModel.loadInitialState()
        let didRecord = await viewModel.recordPresetWater(volumeML: HydrationServing.bottleML)

        #expect(didRecord)
        #expect(viewModel.currentWaterIntakeML == Double(HydrationServing.bottleML))
        #expect(waterUseCase.recordedVolumesML == [HydrationServing.bottleML])
        #expect(analyticsUseCase.trackedEvents.map(\.name) == ["water_logged"])
        #expect(analyticsUseCase.trackedEvents.first?.parameters == [
            "source": .string("drink_water_main"), "serving_type": .string("preset")
        ])
    }

    @MainActor
    @Test("프리셋 기록은 목표 초과 시 차단된다")
    func recordPresetVolumeOverLimit() async {
        let analytics = MockAnalyticsUseCase()
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 900
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            analyticsUseCase: analytics
        )

        await viewModel.loadInitialState()
        let didRecord = await viewModel.recordWater(volumeML: HydrationServing.bottleML)

        #expect(didRecord == false)
        #expect(viewModel.currentWaterIntakeML == 900)
        #expect(waterUseCase.drinkWaterCallCount == 0)
        #expect(analytics.trackedEvents.map(\.name) == ["water_log_failed"])
        #expect(analytics.trackedEvents.first?.parameters["failure_reason"] == .string("daily_goal_exceeded"))
    }

    @MainActor
    @Test("HealthKit 기록 실패 시 성공 후처리를 실행하지 않고 복구 안내를 노출한다")
    func recordWaterFailureDoesNotRunSuccessEffects() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.drinkWaterResult = .failure(.permissionDenied)
        let widgetReloader = SpyWidgetTimelineReloader()
        let analyticsUseCase = MockAnalyticsUseCase()
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: widgetReloader,
            analyticsUseCase: analyticsUseCase
        )

        await viewModel.loadInitialState()
        let didRecord = await viewModel.recordWater(volumeML: HydrationServing.defaultGlassVolumeML)

        #expect(didRecord == false)
        #expect(viewModel.currentWaterIntakeML == 0)
        #expect(viewModel.recentRecordUndo == nil)
        #expect(viewModel.recordSuccessFeedbackMessage == nil)
        #expect(viewModel.isRecording == false)
        #expect(viewModel.recordFailureAlert?.showsOpenSettingsAction == true)
        #expect(
            viewModel.recordFailureAlert?.message ==
            L10n.tr("drinkWaterRecordPermissionFailureDescription")
        )
        #expect(widgetReloader.reloadCallCount == 0)
        #expect(analyticsUseCase.trackedEvents.map(\.name) == ["water_log_failed"])
        #expect(
            analyticsUseCase.trackedEvents.first?.parameters["failure_reason"] ==
            AnalyticsParameterValue.string("healthkit_permission_required")
        )
        waterUseCase.drinkWaterResult = .failure(.systemError)
        #expect(!(await viewModel.drinkWater()))
        #expect(analyticsUseCase.trackedEvents.map(\.name) == ["water_log_failed", "water_log_failed"])
        #expect(analyticsUseCase.trackedEvents.last?.parameters == [
            "source": .string("drink_water_main"),
            "serving_type": .string("default_glass"),
            "failure_reason": .string("healthkit_write_failed")
        ])
    }

    @MainActor
    @Test("직접 입력값은 숫자와 목표 초과 여부를 검증한다")
    func customAmountValidation() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 900
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()

        #expect(viewModel.customAmountValidation(for: "") == .empty)
        #expect(viewModel.customAmountValidation(for: "abc") == .invalid)
        #expect(viewModel.customAmountValidation(for: "101") == .overLimit(remainingML: 100))
        #expect(viewModel.customAmountValidation(for: "100") == .valid(volumeML: 100))
        #expect(viewModel.canRecordCustomAmount("100"))
        #expect(viewModel.canRecordCustomAmount("101") == false)
    }

    @MainActor
    @Test("직접 입력 기록은 입력한 ml 단위를 UseCase에 전달한다")
    func recordCustomAmount() async {
        let waterUseCase = MockDrinkWaterUseCase()
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        let didRecord = await viewModel.recordCustomAmount("180")

        #expect(didRecord)
        #expect(viewModel.currentWaterIntakeML == 180)
        #expect(waterUseCase.recordedVolumesML == [180])
    }

    @MainActor
    @Test("drinkWater는 기록 후 최신 UseCase 값을 다시 반영한다")
    func drinkWaterRefreshesState() async {
        let waterUseCase = MockDrinkWaterUseCase()
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000

        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        await viewModel.drinkWater()

        #expect(viewModel.drinkWaterCount == 1)
        #expect(waterUseCase.drinkWaterCallCount == 1)
    }

    @MainActor
    @Test("기록 후 최근 기록 되돌리기 모델을 만든다")
    func recordWaterCreatesUndoModel() async {
        let waterUseCase = MockDrinkWaterUseCase()
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        await viewModel.recordWater(volumeML: HydrationServing.defaultGlassVolumeML)

        #expect(viewModel.recentRecordUndo != nil)
        #expect(viewModel.recentRecordUndo?.title == L10n.tr("drinkWaterUndoRecordTitle"))
    }

    @MainActor
    @Test("최근 기록 되돌리기는 HealthKit 이벤트 삭제 후 상태와 위젯을 갱신한다")
    func undoRecentRecord() async {
        let waterUseCase = MockDrinkWaterUseCase()
        let widgetReloader = SpyWidgetTimelineReloader()
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: widgetReloader
        )

        await viewModel.loadInitialState()
        await viewModel.recordWater(volumeML: HydrationServing.defaultGlassVolumeML)
        let undoID = viewModel.recentRecordUndo?.id
        let didUndo = await viewModel.undoRecentRecord()

        #expect(didUndo)
        #expect(waterUseCase.deletedHydrationEventIDs.first == undoID)
        #expect(viewModel.currentWaterIntakeML == 0)
        #expect(viewModel.recentRecordUndo == nil)
        #expect(widgetReloader.reloadCallCount == 2)
    }

    @MainActor
    @Test("최근 기록 되돌리기 실패 시 사용자용 오류를 노출한다")
    func undoRecentRecordFailure() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.shouldDeleteHydrationEventSucceed = false
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        await viewModel.recordWater(volumeML: HydrationServing.defaultGlassVolumeML)
        let didUndo = await viewModel.undoRecentRecord()

        #expect(didUndo == false)
        #expect(viewModel.undoErrorMessage == L10n.tr("drinkWaterUndoRecordFailureDescription"))
        #expect(viewModel.recentRecordUndo != nil)
    }

    @MainActor
    @Test("reset은 카운트를 0으로 만들고 UseCase 리셋을 호출한다")
    func reset() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 750
        let userPreferencesUseCase = MockUserPreferencesUseCase()

        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        await viewModel.reset()

        #expect(viewModel.drinkWaterCount == 0)
        #expect(waterUseCase.resetCallCount == 1)
    }

    @MainActor
    @Test("reset 성공 시 최근 기록 되돌리기 상태와 오류를 정리한다")
    func resetClearsUndoState() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.shouldDeleteHydrationEventSucceed = false
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()
        await viewModel.recordWater(volumeML: HydrationServing.defaultGlassVolumeML)
        _ = await viewModel.undoRecentRecord()

        #expect(viewModel.recentRecordUndo != nil)
        #expect(viewModel.undoErrorMessage != nil)

        await viewModel.reset()

        #expect(viewModel.currentWaterIntakeML == 0)
        #expect(viewModel.recentRecordUndo == nil)
        #expect(viewModel.undoErrorMessage == nil)
        #expect(viewModel.recordSuccessFeedbackMessage == nil)
        #expect(waterUseCase.resetCallCount == 1)
    }

    @MainActor
    @Test("reset 실패 시 기존 상태를 유지하고 위젯을 갱신하지 않는다")
    func resetFailureDoesNotRunSuccessEffects() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 750
        waterUseCase.resetResult = .failure(.systemError)
        let widgetReloader = SpyWidgetTimelineReloader()
        let userPreferencesUseCase = MockUserPreferencesUseCase()

        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: widgetReloader
        )

        await viewModel.loadInitialState()
        await viewModel.reset()

        #expect(viewModel.currentWaterIntakeML == 750)
        #expect(waterUseCase.resetCallCount == 1)
        #expect(viewModel.recordFailureAlert?.title == L10n.tr("drinkWaterResetFailureTitle"))
        #expect(widgetReloader.reloadCallCount == 0)
    }

    @MainActor
    @Test("refreshState는 UseCase 최신값으로 상태를 갱신한다")
    func refreshState() async {
        let waterUseCase = MockDrinkWaterUseCase()
        let userPreferencesUseCase = MockUserPreferencesUseCase()

        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()

        waterUseCase.currentWaterIntakeMLValue = 1_250
        userPreferencesUseCase.mainIconValue = .cloud
        userPreferencesUseCase.dailyWaterLimitValue = 2300

        await viewModel.refreshState()

        #expect(viewModel.drinkWaterCount == 5)
        #expect(viewModel.mainIcon == .cloud)
        #expect(viewModel.dailyLimit == 2300)
    }

    @MainActor
    @Test("refreshState는 다음 한 잔 가이드 문구를 갱신한다")
    func refreshNextActionGuide() async {
        let guideUseCase = StubHydrationNextActionGuideUseCase()
        guideUseCase.guideValue = HydrationNextActionGuide(
            state: .approachingRoutine,
            currentIntakeML: 1_250,
            dailyGoalML: 2_000,
            remainingML: 750,
            remainingGlassCount: 3,
            nextRoutine: HydrationNextRoutineContext(
                id: "routine",
                title: "오전 루틴",
                hour: 10,
                minute: 0,
                minutesUntil: 30
            )
        )
        let viewModel = DrinkWaterViewModel(
            waterUseCase: MockDrinkWaterUseCase(),
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            nextActionGuideUseCase: guideUseCase,
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.refreshState()

        #expect(guideUseCase.guideCallCount == 1)
        let nextRoutineTimeText = guideUseCase.guideValue.nextRoutine?.timeText ?? ""
        #expect(viewModel.nextActionBadgeText == L10n.tr("drinkWaterNextActionBadge"))
        #expect(
            viewModel.nextActionHeadline ==
            L10n.tr(
                "drinkWaterNextActionApproachingRoutineHeadlineFormat",
                L10n.tr("drinkWaterNextActionMinutesFormat", 30)
            )
        )
        #expect(
            viewModel.nextActionDescription ==
            L10n.tr(
                "drinkWaterNextActionRoutineDescriptionFormat",
                nextRoutineTimeText,
                L10n.tr("drinkWaterNextActionMinutesFormat", 30),
                L10n.tr("commonMilliliterFormat", 750),
                3
            )
        )
    }

    @MainActor
    @Test("오늘 기록이 0이면 다음 한 잔 안내를 첫 기록 안내로 바꾼다")
    func firstRecordGuideWhenNoIntakeToday() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 0
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 2_000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()

        #expect(viewModel.isFirstRecordGuideActive)
        #expect(
            viewModel.nextActionHeadline ==
            L10n.tr("drinkWaterNextActionFirstRecordHeadline")
        )
        #expect(
            viewModel.nextActionDescription ==
            L10n.tr(
                "drinkWaterNextActionFirstRecordDescriptionFormat",
                L10n.tr("drinkWaterButtonTitle"),
                L10n.tr("commonMilliliterFormat", HydrationServing.defaultGlassVolumeML)
            )
        )
    }

    @MainActor
    @Test("첫 잔 기록 후에는 기존 다음 한 잔 안내로 돌아간다")
    func firstRecordGuideEndsAfterFirstRecord() async {
        let waterUseCase = MockDrinkWaterUseCase()
        let guideUseCase = StubHydrationNextActionGuideUseCase()
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 2_000
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: guideUseCase,
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.loadInitialState()

        #expect(viewModel.isFirstRecordGuideActive)

        guideUseCase.guideValue = HydrationNextActionGuide.make(
            currentIntakeML: Double(HydrationServing.defaultGlassVolumeML),
            dailyGoalML: 2_000
        )
        await viewModel.drinkWater()

        #expect(viewModel.isFirstRecordGuideActive == false)
        #expect(
            viewModel.nextActionHeadline ==
            L10n.tr("drinkWaterNextActionReadyHeadline")
        )
        #expect(
            viewModel.nextActionDescription ==
            L10n.tr(
                "drinkWaterNextActionRemainingDescriptionFormat",
                L10n.tr("commonMilliliterFormat", 1_750),
                7
            )
        )
    }

    @MainActor
    @Test("목표가 없으면 첫 기록 안내 대신 목표 설정 안내를 유지한다")
    func firstRecordGuideInactiveWhenGoalMissing() async {
        let guideUseCase = StubHydrationNextActionGuideUseCase()
        guideUseCase.guideValue = HydrationNextActionGuide.make(
            currentIntakeML: 0,
            dailyGoalML: 0
        )
        let viewModel = DrinkWaterViewModel(
            waterUseCase: MockDrinkWaterUseCase(),
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            nextActionGuideUseCase: guideUseCase,
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.refreshState()

        #expect(viewModel.isFirstRecordGuideActive == false)
        #expect(
            viewModel.nextActionHeadline ==
            L10n.tr("drinkWaterNextActionNeedsGoalHeadline")
        )
    }

    @MainActor
    @Test("루틴이 임박하면 기록이 0이어도 루틴 안내를 우선한다")
    func firstRecordGuideYieldsToApproachingRoutine() async {
        let guideUseCase = StubHydrationNextActionGuideUseCase()
        guideUseCase.guideValue = HydrationNextActionGuide(
            state: .approachingRoutine,
            currentIntakeML: 0,
            dailyGoalML: 2_000,
            remainingML: 2_000,
            remainingGlassCount: 8,
            nextRoutine: HydrationNextRoutineContext(
                id: "routine",
                title: "오전 루틴",
                hour: 10,
                minute: 0,
                minutesUntil: 30
            )
        )
        let viewModel = DrinkWaterViewModel(
            waterUseCase: MockDrinkWaterUseCase(),
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            nextActionGuideUseCase: guideUseCase,
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )

        await viewModel.refreshState()

        #expect(viewModel.isFirstRecordGuideActive == false)
        #expect(
            viewModel.nextActionHeadline ==
            L10n.tr(
                "drinkWaterNextActionApproachingRoutineHeadlineFormat",
                L10n.tr("drinkWaterNextActionMinutesFormat", 30)
            )
        )
    }

    @MainActor
    @Test("성공한 목표 달성 기록은 리뷰 요청 one-shot을 만든다")
    func goalAchievementCreatesAppReviewRequest() async {
        let now = Date.now
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 750
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1_000
        let appReviewRequestUseCase = MockAppReviewRequestUseCase()
        appReviewRequestUseCase.shouldRequestValue = true
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appReviewRequestUseCase: appReviewRequestUseCase,
            appInfoProvider: StaticAppInfoProvider(
                appVersion: "2.0.0",
                appBuildNumber: "1"
            ),
            nowProvider: { now }
        )

        await viewModel.loadInitialState()
        await viewModel.drinkWater()

        #expect(appReviewRequestUseCase.eligibilityCallCount == 1)
        #expect(appReviewRequestUseCase.previousIntakeML == 750)
        #expect(appReviewRequestUseCase.currentIntakeML == 1_000)
        #expect(appReviewRequestUseCase.eligibilityMarketingVersion == "2.0.0")
        #expect(appReviewRequestUseCase.eligibilityReferenceDate == now)
        #expect(viewModel.pendingAppReviewRequestID != nil)
    }

    @MainActor
    @Test("목표 미달 또는 기록 실패에서는 리뷰 자격을 확인하지 않는다")
    func ineligibleRecordDoesNotCreateAppReviewRequest() async {
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1_000
        let appReviewRequestUseCase = MockAppReviewRequestUseCase()
        appReviewRequestUseCase.shouldRequestValue = true
        let belowGoalWaterUseCase = MockDrinkWaterUseCase()
        belowGoalWaterUseCase.currentWaterIntakeMLValue = 500
        let belowGoalViewModel = DrinkWaterViewModel(
            waterUseCase: belowGoalWaterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appReviewRequestUseCase: appReviewRequestUseCase,
            appInfoProvider: StaticAppInfoProvider(
                appVersion: "2.0.0",
                appBuildNumber: "1"
            )
        )

        await belowGoalViewModel.loadInitialState()
        await belowGoalViewModel.drinkWater()

        #expect(appReviewRequestUseCase.eligibilityCallCount == 0)
        #expect(belowGoalViewModel.pendingAppReviewRequestID == nil)

        let failedWaterUseCase = MockDrinkWaterUseCase()
        failedWaterUseCase.currentWaterIntakeMLValue = 750
        failedWaterUseCase.drinkWaterResult = .failure(.systemError)
        let failedViewModel = DrinkWaterViewModel(
            waterUseCase: failedWaterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appReviewRequestUseCase: appReviewRequestUseCase,
            appInfoProvider: StaticAppInfoProvider(
                appVersion: "2.0.0",
                appBuildNumber: "1"
            )
        )

        await failedViewModel.loadInitialState()
        await failedViewModel.drinkWater()

        #expect(appReviewRequestUseCase.eligibilityCallCount == 0)
        #expect(failedViewModel.pendingAppReviewRequestID == nil)
    }

    @MainActor
    @Test("리뷰 요청 one-shot은 한 번만 소비하고 시도 이벤트를 남긴다")
    func appReviewRequestIsConsumedOnce() async {
        let now = Date.now
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 750
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1_000
        let appReviewRequestUseCase = MockAppReviewRequestUseCase()
        appReviewRequestUseCase.shouldRequestValue = true
        let analyticsUseCase = MockAnalyticsUseCase()
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            analyticsUseCase: analyticsUseCase,
            appReviewRequestUseCase: appReviewRequestUseCase,
            appInfoProvider: StaticAppInfoProvider(
                appVersion: "2.0.0",
                appBuildNumber: "1"
            ),
            nowProvider: { now }
        )

        await viewModel.loadInitialState()
        await viewModel.drinkWater()
        let requestID = viewModel.pendingAppReviewRequestID!

        let firstConsumption = viewModel.consumePendingAppReviewRequest(id: requestID)
        let secondConsumption = viewModel.consumePendingAppReviewRequest(id: requestID)

        #expect(firstConsumption)
        #expect(secondConsumption == false)
        #expect(viewModel.pendingAppReviewRequestID == nil)
        #expect(appReviewRequestUseCase.recordAttemptCallCount == 1)
        #expect(appReviewRequestUseCase.attemptedMarketingVersion == "2.0.0")
        #expect(appReviewRequestUseCase.attemptReferenceDate == now)
        #expect(analyticsUseCase.trackedEvents.map(\.name) == [
            "water_logged",
            "app_review_request_attempted"
        ])
        #expect(
            analyticsUseCase.trackedEvents.last?.parameters["source"] ==
            .string("drink_water_main")
        )
        #expect(
            analyticsUseCase.trackedEvents.last?.parameters["context"] ==
            .string("sustained_goal_achievement")
        )
    }

    @MainActor
    @Test("취소하거나 목표 달성 기록을 되돌리거나 초기화하면 리뷰 요청을 폐기한다")
    func appReviewRequestCancellationPaths() async {
        let waterUseCase = MockDrinkWaterUseCase()
        waterUseCase.currentWaterIntakeMLValue = 750
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimitValue = 1_000
        let appReviewRequestUseCase = MockAppReviewRequestUseCase()
        appReviewRequestUseCase.shouldRequestValue = true
        let viewModel = DrinkWaterViewModel(
            waterUseCase: waterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appReviewRequestUseCase: appReviewRequestUseCase,
            appInfoProvider: StaticAppInfoProvider(
                appVersion: "2.0.0",
                appBuildNumber: "1"
            )
        )

        await viewModel.loadInitialState()
        await viewModel.drinkWater()
        let undoneRequestID = viewModel.pendingAppReviewRequestID!

        await viewModel.undoRecentRecord()

        #expect(viewModel.consumePendingAppReviewRequest(id: undoneRequestID) == false)
        #expect(appReviewRequestUseCase.recordAttemptCallCount == 0)

        await viewModel.drinkWater()
        let cancelledRequestID = viewModel.pendingAppReviewRequestID!

        viewModel.cancelPendingAppReviewRequest(id: cancelledRequestID)

        #expect(viewModel.consumePendingAppReviewRequest(id: cancelledRequestID) == false)
        #expect(appReviewRequestUseCase.recordAttemptCallCount == 0)

        await viewModel.undoRecentRecord()
        await viewModel.drinkWater()
        #expect(viewModel.pendingAppReviewRequestID != nil)

        await viewModel.reset()

        #expect(viewModel.pendingAppReviewRequestID == nil)
        #expect(appReviewRequestUseCase.recordAttemptCallCount == 0)
    }

    @MainActor
    @Test("실험 군별 실제 노출만 집계하고 동일 공백에서 재노출하지 않는다",
          arguments: [HydrationComebackMode.disabled, .baseline, .card])
    func comebackExposure(mode: HydrationComebackMode) async {
        let repository = StubHydrationComebackRepository()
        let analytics = MockAnalyticsUseCase()
        let viewModel = makeComebackViewModel(mode: mode, repository: repository, analytics: analytics)

        #expect(await viewModel.prepareComebackIfNeeded() == (mode != .disabled))
        #expect(analytics.trackedEvents.isEmpty)
        #expect(repository.lastHandledDate == nil)
        viewModel.trackComebackPresentation()
        viewModel.trackComebackPresentation()

        #expect(viewModel.isComebackCardVisible == (mode == .card))
        let expectedNames = mode == .disabled ? [] : mode == .baseline
            ? ["hydration_comeback_eligible"] : ["hydration_comeback_eligible", "hydration_comeback_viewed"]
        #expect(analytics.trackedEvents.map(\.name) == expectedNames)
        #expect(analytics.trackedEvents.allSatisfy { $0.parameters["context"] == .string("comeback_\(mode.rawValue)") })

        viewModel.endComebackPresentation()
        #expect(await viewModel.prepareComebackIfNeeded() == false)
        let restarted = makeComebackViewModel(mode: mode, repository: repository, analytics: analytics)
        #expect(await restarted.prepareComebackIfNeeded() == false)
    }

    @MainActor
    @Test("닫은 공백은 다시 보여주지 않고 새 기록 이후의 새 공백은 다시 판정한다")
    func comebackDismissalAndNewGap() async {
        let repository = StubHydrationComebackRepository()
        let analytics = MockAnalyticsUseCase()
        let viewModel = makeComebackViewModel(repository: repository, analytics: analytics)
        #expect(await viewModel.prepareComebackIfNeeded())

        viewModel.dismissComeback()
        viewModel.dismissComeback()

        #expect(viewModel.isComebackCardVisible == false)
        #expect(analytics.trackedEvents.filter { $0.name == "hydration_comeback_dismissed" }.count == 1)
        #expect(await viewModel.prepareComebackIfNeeded() == false)
        let later = makeComebackViewModel(
            repository: repository,
            analytics: analytics,
            referenceDate: Date(timeIntervalSince1970: 1_780_000_000 + 864_000)
        )
        #expect(await later.prepareComebackIfNeeded())
    }

    @MainActor
    @Test("컴백 CTA도 기존 저장/오류 경로를 사용하고 중복 탭을 집계하지 않는다", arguments: [true, false])
    func comebackRecording(succeeds: Bool) async {
        let water = MockDrinkWaterUseCase()
        water.shouldSuspendNextDrinkWater = true
        water.drinkWaterResult = succeeds ? .success : .failure(.systemError)
        let analytics = MockAnalyticsUseCase()
        let viewModel = makeComebackViewModel(water: water, analytics: analytics)
        #expect(await viewModel.prepareComebackIfNeeded())

        let recording = Task { await viewModel.drinkWater() }
        while !water.hasPendingDrinkWater {
            await Task.yield()
        }
        #expect(await viewModel.drinkWater() == false)
        water.resumeDrinkWater()
        #expect(await recording.value == succeeds)

        #expect(water.recordedVolumesML == [HydrationServing.defaultGlassVolumeML])
        #expect(analytics.trackedEvents.filter { $0.name == "hydration_comeback_viewed" }.count == 1)
        #expect(analytics.trackedEvents.filter { $0.name == "hydration_comeback_cta_tapped" }.count == 1)
        let results = analytics.trackedEvents.filter { $0.name == "hydration_comeback_record_result" }
        #expect(results.count == 1)
        #expect(results.first?.parameters["status"] == .string(succeeds ? "success" : "failed"))
        #expect(analytics.trackedEvents.filter { $0.name == "water_logged" }.count == (succeeds ? 1 : 0))
        #expect(viewModel.isComebackCardVisible == !succeeds)
        #expect((viewModel.recordFailureAlert == nil) == succeeds)
    }

    @MainActor
    @Test("오늘 외부 기록이나 취소된 진입은 노출과 처리 시각을 남기지 않는다")
    func comebackSuppressedBeforePresentation() async {
        let water = MockDrinkWaterUseCase()
        water.currentWaterIntakeMLValue = Double(HydrationServing.defaultGlassVolumeML)
        let repository = StubHydrationComebackRepository()
        let analytics = MockAnalyticsUseCase()
        let viewModel = makeComebackViewModel(repository: repository, water: water, analytics: analytics)
        #expect(await viewModel.prepareComebackIfNeeded() == false)

        water.currentWaterIntakeMLValue = 0
        let cancelled = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            return await viewModel.prepareComebackIfNeeded()
        }
        #expect(await cancelled.value == false)
        #expect(await viewModel.prepareComebackIfNeeded())
        viewModel.endComebackPresentation()
        viewModel.trackComebackPresentation()
        #expect(repository.lastHandledDate == nil)
        #expect(analytics.trackedEvents.isEmpty)
    }

    @MainActor
    private func makeComebackViewModel(
        mode: HydrationComebackMode = .card,
        repository: StubHydrationComebackRepository = StubHydrationComebackRepository(),
        water: MockDrinkWaterUseCase = MockDrinkWaterUseCase(),
        analytics: MockAnalyticsUseCase,
        referenceDate: Date = Date(timeIntervalSince1970: 1_780_000_000)
    ) -> DrinkWaterViewModel {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul")!
        let progress = MockHydrationProgressUseCase()
        progress.snapshot = HydrationProgressSnapshot(
            dailyGoalML: 2000,
            weeklyAverageML: 0,
            monthlyAverageML: 0,
            weeklyAchievementRate: 0,
            monthlyAchievementRate: 0,
            weeklyAchievedDays: 0,
            monthlyAchievedDays: 0,
            weeklyElapsedDays: 1,
            monthlyElapsedDays: 1,
            currentStreak: 0,
            recentRecordDate: calendar.date(byAdding: .day, value: -3, to: referenceDate),
            isEmpty: false
        )
        return DrinkWaterViewModel(
            waterUseCase: water,
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            analyticsUseCase: analytics,
            progressUseCase: progress,
            comebackRepository: repository,
            comebackMode: mode,
            calendar: calendar,
            nowProvider: { referenceDate }
        )
    }
}

private final class StubHydrationComebackRepository: HydrationComebackRepository, @unchecked Sendable {
    var lastHandledDate: Date?

    func fetchLastHandledDate() -> Date? { lastHandledDate }
    func saveLastHandledDate(_ date: Date) { lastHandledDate = date }
}

private final class SpyWidgetTimelineReloader: WidgetTimelineReloading, @unchecked Sendable {
    private(set) var reloadCallCount = 0

    func reloadAllTimelines() {
        reloadCallCount += 1
    }
}

private final class StubHydrationNextActionGuideUseCase: HydrationNextActionGuideUseCase, @unchecked Sendable {
    var guideValue = HydrationNextActionGuide.make(
        currentIntakeML: 0,
        dailyGoalML: 2_000
    )
    var readError: RoutineStorageError?
    private(set) var guideCallCount = 0

    func guide(referenceDate: Date, calendar: Calendar) async throws -> HydrationNextActionGuide {
        guideCallCount += 1
        if let readError { throw readError }
        return guideValue
    }
}

extension DrinkWaterViewModelTests {
    @MainActor
    @Test("조회 실패와 정상 0을 구분하고 재시도 시 마지막 정상 값을 갱신한다")
    func readFailureAndRecovery() async {
        let water = MockDrinkWaterUseCase()
        let model = DrinkWaterViewModel(
            waterUseCase: water,
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )
        water.readError = CocoaError(.fileReadUnknown)
        await model.refreshState()
        #expect(model.hasReadError)
        #expect(!model.hasCurrentIntake)

        water.readError = nil
        await model.refreshState()
        #expect(!model.hasReadError)
        #expect(model.hasCurrentIntake)
        #expect(model.currentWaterIntakeML == 0)

        water.currentWaterIntakeMLValue = 500
        await model.refreshState()
        water.readError = CocoaError(.fileReadUnknown)
        await model.refreshState()
        #expect(model.hasReadError)
        #expect(model.hasCurrentIntake)
        #expect(model.currentWaterIntakeML == 500)
        #expect(!model.isRecordable(volumeML: HydrationServing.defaultGlassVolumeML))
    }

    @MainActor
    @Test("기록 직전 조회 실패는 저장을 차단한다")
    func preflightReadFailureDoesNotWrite() async {
        let analytics = MockAnalyticsUseCase()
        let water = MockDrinkWaterUseCase()
        let model = DrinkWaterViewModel(
            waterUseCase: water,
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            analyticsUseCase: analytics
        )
        await model.refreshState()
        water.loggingReadError = CocoaError(.fileReadUnknown)
        #expect(!(await model.drinkWater()))
        #expect(model.hasReadError)
        #expect(water.drinkWaterCallCount == 0)
        #expect(analytics.trackedEvents.map(\.name) == ["water_log_failed"])
        #expect(analytics.trackedEvents.first?.parameters["failure_reason"] == .string("preflight_read_failed"))
    }

    @MainActor
    @Test("저장 후 조회 실패는 저장 성공을 유지하고 조회 재시도로 중복 저장하지 않는다")
    func successfulWriteFailedRefreshRetriesOnlyRead() async {
        let water = MockDrinkWaterUseCase()
        water.readErrorAfterWrite = CocoaError(.fileReadUnknown)
        let model = DrinkWaterViewModel(
            waterUseCase: water,
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader()
        )
        await model.refreshState()
        #expect(await model.drinkWater())
        #expect(model.hasReadError)
        #expect(model.recordFailureAlert == nil)
        #expect(model.recordSuccessFeedbackMessage != nil)
        #expect(model.recentRecordUndo == nil)
        await model.refreshState()
        #expect(water.drinkWaterCallCount == 1)

        water.readError = nil
        await model.refreshState()
        #expect(!model.hasReadError)
        #expect(model.currentWaterIntakeML == Double(HydrationServing.defaultGlassVolumeML))
        #expect(model.recentRecordUndo != nil)
        #expect(water.drinkWaterCallCount == 1)
    }

    @MainActor
    @Test("날짜가 바뀐 뒤 실패하면 전날 값을 오늘 값으로 노출하지 않는다")
    func previousDayIsNotCurrentIntake() async {
        let clock = ReadRecoveryClock()
        let water = MockDrinkWaterUseCase()
        water.currentWaterIntakeMLValue = 500
        let model = DrinkWaterViewModel(
            waterUseCase: water,
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            nextActionGuideUseCase: StubHydrationNextActionGuideUseCase(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            nowProvider: { clock.date }
        )
        await model.refreshState()
        #expect(model.hasCurrentIntake)
        clock.date = clock.date.addingTimeInterval(86_400)
        water.readError = CocoaError(.fileReadUnknown)
        await model.refreshState()
        #expect(model.hasReadError)
        #expect(!model.hasCurrentIntake)
    }
}

private final class ReadRecoveryClock: @unchecked Sendable {
    var date = Date.now
}
