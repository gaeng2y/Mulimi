@testable import AccountInterface
@testable import AccountModel
import Foundation
@testable import HydrationInterface
@testable import HydrationModel
@testable import LocalizationImplement
@testable import RoutineImplement
@testable import RoutineInterface
@testable import RoutineModel
import Testing

@Suite("ProfileRoutineViewModel Tests")
struct ProfileRoutineViewModelTests {
    private final class SpyRoutineUseCase: RoutineUseCase, @unchecked Sendable {
        var routines: [HydrationRoutine] = []
        var authorizationStatus: RoutineNotificationAuthorizationStatus = .notDetermined
        var requestAuthorizationResult: Result<RoutineNotificationAuthorizationStatus, Error> = .success(.authorized)
        var saveRoutineError: Error?
        var deleteRoutineError: Error?
        var onAuthorization: (@MainActor @Sendable () async -> Void)?
        var onDelete: (@MainActor @Sendable () async -> Void)?
        private(set) var deleteCount = 0
        private(set) var saveCount = 0
        private(set) var savedRoutine: HydrationRoutine?
        private(set) var deletedRoutineID: UUID?
        private(set) var requestAuthorizationCallCount = 0

        var readError: RoutineStorageError?

        func fetchRoutines() throws -> [HydrationRoutine] {
            if let readError { throw readError }
            return routines
        }

        var checkError: RoutineError?
        var checks: [Bool] = []

        func checkAlarmSchedule(repair: Bool) async throws {
            checks.append(repair)
            if let checkError { throw checkError }
        }

        func notificationAuthorizationStatus() async -> RoutineNotificationAuthorizationStatus {
            if let action = onAuthorization {
                onAuthorization = nil
                await action()
            }
            return authorizationStatus
        }

        func requestNotificationAuthorization() async throws -> RoutineNotificationAuthorizationStatus {
            requestAuthorizationCallCount += 1
            switch requestAuthorizationResult {
            case .success(let status):
                authorizationStatus = status
                return status
            case .failure(let error):
                throw error
            }
        }

        func saveRoutine(_ routine: HydrationRoutine) async throws {
            saveCount += 1
            if let saveRoutineError {
                throw saveRoutineError
            }

            savedRoutine = routine
            if let index = routines.firstIndex(where: { $0.id == routine.id }) {
                routines[index] = routine
            } else {
                routines.append(routine)
            }
        }

        func deleteRoutine(id: UUID) async throws {
            deleteCount += 1
            if let action = onDelete {
                onDelete = nil
                await action()
            }
            if let deleteRoutineError { throw deleteRoutineError }
            deletedRoutineID = id
            routines.removeAll { $0.id == id }
        }
    }

    private final class SpyDrinkWaterUseCase: DrinkWaterUseCase, @unchecked Sendable {
        var readError: Error?
        var currentWaterIntakeMLValue = 0.0

        var currentWaterIntakeML: Double {
            get async throws {
                if let readError { throw readError }
                return currentWaterIntakeMLValue
            }
        }

        func waterIntakeForLogging() async throws -> Double {
            try await currentWaterIntakeML
        }

        func hydrationEvents(on date: Date) async throws -> [HydrationEvent] {
            []
        }

        func hydrationEvents(in interval: DateInterval) async throws -> [HydrationEvent] {
            []
        }

        func migrateLegacyDataIfNeeded() async {}

        func drinkWater() async -> HydrationWriteResult {
            .success
        }

        func drinkWater(volumeML: Int, idempotencyKey: String? = nil) async -> HydrationWriteResult {
            .success
        }

        func deleteHydrationEvent(id: UUID) async -> Bool {
            false
        }

        func reset() async -> HydrationWriteResult {
            .success
        }
    }

    private final class SpyRoutineRecommendationUseCase: RoutineRecommendationUseCase, @unchecked Sendable {
        var recommendations: [HydrationRoutineRecommendation] = []
        private(set) var fetchCallCount = 0

        func fetchRecommendations(
            referenceDate: Date,
            calendar: Calendar
        ) async throws -> [HydrationRoutineRecommendation] {
            fetchCallCount += 1
            return recommendations
        }
    }

    private final class SpyUserPreferencesUseCase: UserPreferencesUseCase, @unchecked Sendable {
        var dailyWaterLimit: Double = 2000

        func getMainIcon() -> MainIcon {
            .drop
        }

        func setMainIcon(_ icon: MainIcon) {}

        func getDailyWaterLimit() -> Double {
            dailyWaterLimit
        }

        func setDailyWaterLimit(_ limit: Double) {
            dailyWaterLimit = limit
        }

        func hasCompletedOnboarding() -> Bool {
            true
        }

        func setHasCompletedOnboarding(_ completed: Bool) {}

    }

    @MainActor
    private func makeViewModel(
        routineUseCase: SpyRoutineUseCase = SpyRoutineUseCase(),
        routineRecommendationUseCase: SpyRoutineRecommendationUseCase = SpyRoutineRecommendationUseCase(),
        drinkWaterUseCase: SpyDrinkWaterUseCase = SpyDrinkWaterUseCase(),
        userPreferencesUseCase: SpyUserPreferencesUseCase = SpyUserPreferencesUseCase(),
        now: Date? = nil
    ) -> ProfileRoutineViewModel {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul")!
        let referenceDate = now ?? makeDate(year: 2026, month: 3, day: 16, hour: 10, minute: 30)

        return ProfileRoutineViewModel(
            routineUseCase: routineUseCase,
            routineRecommendationUseCase: routineRecommendationUseCase,
            drinkWaterUseCase: drinkWaterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            calendar: calendar,
            nowProvider: { referenceDate }
        )
    }

    @MainActor
    private func makeDate(year: Int, month: Int, day: Int, hour: Int, minute: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    @MainActor
    @Test("루틴이 없으면 empty 상태 요약을 노출한다")
    func emptyStateSummary() async {
        let useCase = SpyRoutineUseCase()
        let viewModel = makeViewModel(routineUseCase: useCase)

        await viewModel.load()

        #expect(viewModel.hasConfiguredRoutine == false)
        #expect(viewModel.activeRoutineCount == 0)
        #expect(viewModel.summaryBadgeText == L10n.tr("profileRoutineStatusEmptyBadge"))
        #expect(viewModel.summaryHeadline == L10n.tr("profileRoutineEmptyHeadline"))
        #expect(viewModel.summaryDescription == L10n.tr("profileRoutineEmptyDescription"))
        #expect(viewModel.notificationStatus == .notDetermined)
    }

    @MainActor
    @Test("루틴이 있으면 요약과 상세 상태를 함께 계산한다")
    func configuredStateSummary() async {
        let routine = HydrationRoutine(
            title: "출근 전 알림",
            hour: 9,
            minute: 0,
            weekdays: [.monday, .tuesday, .wednesday, .thursday, .friday],
            isEnabled: true
        )
        let useCase = SpyRoutineUseCase()
        useCase.routines = [routine]
        useCase.authorizationStatus = .authorized
        let viewModel = makeViewModel(routineUseCase: useCase)

        await viewModel.load()

        #expect(viewModel.hasConfiguredRoutine)
        #expect(viewModel.activeRoutineCount == 1)
        #expect(viewModel.summaryBadgeText == L10n.tr("profileRoutineStatusActiveCountFormat", 1))
        #expect(viewModel.summaryHeadline == L10n.tr("profileRoutineConfiguredHeadline"))
        #expect(viewModel.summaryDescription == "\(routine.timeText) · \(routine.weekdayText)")
        #expect(viewModel.notificationStatus == .authorized)
        #expect(viewModel.displayedRoutines == [routine])
    }

    @MainActor
    @Test("load는 추천 루틴 카드를 함께 계산한다")
    func loadRecommendations() async {
        let recommendationUseCase = SpyRoutineRecommendationUseCase()
        recommendationUseCase.recommendations = [
            HydrationRoutineRecommendation(
                kind: .morningStart,
                hour: 9,
                minute: 0,
                weekdays: [.monday, .tuesday, .wednesday, .thursday, .friday]
            )
        ]
        let viewModel = makeViewModel(routineRecommendationUseCase: recommendationUseCase)

        await viewModel.load()

        #expect(recommendationUseCase.fetchCallCount == 1)
        #expect(viewModel.recommendationCards.count == 1)
        #expect(viewModel.recommendationCards.first?.title == L10n.tr("profileRoutineRecommendationMorningTitle"))
    }

    @MainActor
    @Test("추천 루틴을 선택하면 초안이 채워진 상태로 에디터를 연다")
    func presentRecommendation() async {
        let recommendationUseCase = SpyRoutineRecommendationUseCase()
        recommendationUseCase.recommendations = [
            HydrationRoutineRecommendation(
                kind: .afternoonGap,
                hour: 15,
                minute: 0,
                weekdays: [.monday, .wednesday, .friday]
            )
        ]
        let viewModel = makeViewModel(routineRecommendationUseCase: recommendationUseCase)

        await viewModel.load()
        viewModel.presentRecommendation(id: viewModel.recommendationCards[0].id)

        #expect(viewModel.isEditorPresented)
        #expect(viewModel.editorDraft.title == L10n.tr("profileRoutineRecommendationAfternoonRoutineName"))
        #expect(viewModel.editorDraft.selectedWeekdays == Set([.monday, .wednesday, .friday]))
    }

    @MainActor
    @Test("루틴 ID로 수정 에디터를 열 수 있다")
    func presentEditRoutineByID() async {
        let routine = HydrationRoutine(
            title: "출근 전 물",
            hour: 8,
            minute: 30,
            weekdays: [.monday, .tuesday, .wednesday, .thursday, .friday],
            isEnabled: true
        )
        let useCase = SpyRoutineUseCase()
        useCase.routines = [routine]
        let viewModel = makeViewModel(routineUseCase: useCase)

        await viewModel.load()
        viewModel.presentEditRoutine(id: routine.id)

        #expect(viewModel.isEditorPresented)
        #expect(viewModel.editorDraft.id == routine.id)
        #expect(viewModel.editorDraft.title == routine.title)
    }

    @MainActor
    @Test("saveDraft는 유효한 루틴을 저장하고 시트를 닫는다")
    func saveDraft() async {
        let useCase = SpyRoutineUseCase()
        useCase.authorizationStatus = .authorized
        let viewModel = makeViewModel(routineUseCase: useCase)

        viewModel.presentCreateRoutine()
        viewModel.editorDraft.title = "오후 루틴"
        viewModel.editorDraft.selectedWeekdays = [.monday, .wednesday]

        await viewModel.saveDraft()

        #expect(useCase.savedRoutine?.title == "오후 루틴")
        #expect(viewModel.isEditorPresented == false)
        #expect(viewModel.displayedRoutines.count == 1)
    }

    @MainActor
    @Test("saveDraft는 권한이 미정이면 권한 요청 안내를 먼저 노출한다")
    func saveDraftShowsAuthorizationPromptWhenStatusIsNotDetermined() async {
        let useCase = SpyRoutineUseCase()
        useCase.authorizationStatus = .notDetermined
        let viewModel = makeViewModel(routineUseCase: useCase)

        viewModel.presentCreateRoutine()
        viewModel.editorDraft.title = "오후 루틴"
        viewModel.editorDraft.selectedWeekdays = [.monday, .wednesday]

        await viewModel.saveDraft()

        #expect(useCase.savedRoutine == nil)
        #expect(viewModel.permissionPrompt == .requestAuthorization)
        #expect(viewModel.isEditorPresented == true)
    }

    @MainActor
    @Test("권한 요청이 허용되면 활성 루틴을 저장하고 에디터를 닫는다")
    func requestDraftAuthorizationAndSave() async {
        let useCase = SpyRoutineUseCase()
        useCase.authorizationStatus = .notDetermined
        useCase.requestAuthorizationResult = .success(.authorized)
        let viewModel = makeViewModel(routineUseCase: useCase)

        viewModel.presentCreateRoutine()
        viewModel.editorDraft.title = "오후 루틴"
        viewModel.editorDraft.selectedWeekdays = [.monday, .wednesday]
        await viewModel.saveDraft()
        await viewModel.requestDraftNotificationAuthorization()

        #expect(useCase.requestAuthorizationCallCount == 1)
        #expect(useCase.savedRoutine?.isEnabled == true)
        #expect(viewModel.permissionPrompt == nil)
        #expect(viewModel.isEditorPresented == false)
    }

    @MainActor
    @Test("saveDraft는 권한이 거부된 상태면 설정 이동 안내를 노출한다")
    func saveDraftShowsOpenSettingsPromptWhenDenied() async {
        let useCase = SpyRoutineUseCase()
        useCase.authorizationStatus = .denied
        let viewModel = makeViewModel(routineUseCase: useCase)

        viewModel.presentCreateRoutine()
        viewModel.editorDraft.title = "오후 루틴"
        viewModel.editorDraft.selectedWeekdays = [.monday, .wednesday]

        await viewModel.saveDraft()

        #expect(useCase.savedRoutine == nil)
        #expect(viewModel.permissionPrompt == .openSettings)
        #expect(viewModel.isEditorPresented == true)
    }

    @MainActor
    @Test("알림 없이 저장을 선택하면 비활성 루틴으로 저장한다")
    func saveDraftWithoutNotifications() async {
        let useCase = SpyRoutineUseCase()
        useCase.authorizationStatus = .denied
        let viewModel = makeViewModel(routineUseCase: useCase)

        viewModel.presentCreateRoutine()
        viewModel.editorDraft.title = "오후 루틴"
        viewModel.editorDraft.selectedWeekdays = [.monday, .wednesday]
        await viewModel.saveDraft()
        await viewModel.saveDraftWithoutNotifications()

        #expect(useCase.savedRoutine?.isEnabled == false)
        #expect(viewModel.permissionPrompt == nil)
        #expect(viewModel.isEditorPresented == false)
    }

    @MainActor
    @Test("스케줄 실패 시 루틴을 저장하지 않고 재시도 안내를 유지한다")
    func saveDraftScheduleFailureKeepsEditorOpen() async {
        let useCase = SpyRoutineUseCase()
        useCase.authorizationStatus = .authorized
        useCase.saveRoutineError = RoutineError.scheduleFailed
        let viewModel = makeViewModel(routineUseCase: useCase)

        viewModel.presentCreateRoutine()
        viewModel.editorDraft.title = "오후 루틴"
        viewModel.editorDraft.selectedWeekdays = [.monday, .wednesday]

        await viewModel.saveDraft()

        #expect(useCase.savedRoutine == nil)
        #expect(viewModel.displayedRoutines.isEmpty)
        #expect(viewModel.permissionPrompt == .scheduleFailure)
        #expect(viewModel.isEditorPresented)
    }

    @MainActor
    @Test("스케줄 실패 후 알림 없이 저장하면 비활성 루틴으로 저장한다")
    func saveDraftWithoutNotificationsAfterScheduleFailure() async {
        let useCase = SpyRoutineUseCase()
        useCase.authorizationStatus = .authorized
        useCase.saveRoutineError = RoutineError.scheduleFailed
        let viewModel = makeViewModel(routineUseCase: useCase)

        viewModel.presentCreateRoutine()
        viewModel.editorDraft.title = "오후 루틴"
        viewModel.editorDraft.selectedWeekdays = [.monday, .wednesday]
        await viewModel.saveDraft()

        useCase.saveRoutineError = nil
        await viewModel.saveDraftWithoutNotifications()

        #expect(useCase.savedRoutine?.isEnabled == false)
        #expect(viewModel.permissionPrompt == nil)
        #expect(viewModel.isEditorPresented == false)
    }

    @MainActor
    @Test("saveDraft는 요일이 없으면 검증 에러를 노출한다")
    func saveDraftValidation() async {
        let useCase = SpyRoutineUseCase()
        let viewModel = makeViewModel(routineUseCase: useCase)

        viewModel.presentCreateRoutine()
        viewModel.editorDraft.title = "오후 루틴"
        viewModel.editorDraft.selectedWeekdays = []

        await viewModel.saveDraft()

        #expect(viewModel.errorMessage == L10n.tr("profileRoutineValidationError"))
    }

    @MainActor
    @Test("오늘 활성 루틴과 현재 섭취량으로 권장 섭취 가이드를 계산한다")
    func guidanceSummary() async {
        let morningRoutine = HydrationRoutine(
            title: "오전 루틴",
            hour: 9,
            minute: 0,
            weekdays: [.monday],
            isEnabled: true
        )
        let eveningRoutine = HydrationRoutine(
            title: "오후 루틴",
            hour: 18,
            minute: 0,
            weekdays: [.monday],
            isEnabled: true
        )
        let routineUseCase = SpyRoutineUseCase()
        routineUseCase.routines = [morningRoutine, eveningRoutine]
        let drinkWaterUseCase = SpyDrinkWaterUseCase()
        drinkWaterUseCase.currentWaterIntakeMLValue = 750
        let userPreferencesUseCase = SpyUserPreferencesUseCase()
        userPreferencesUseCase.dailyWaterLimit = 2000
        let now = makeDate(year: 2026, month: 3, day: 16, hour: 10, minute: 30)
        let viewModel = makeViewModel(
            routineUseCase: routineUseCase,
            drinkWaterUseCase: drinkWaterUseCase,
            userPreferencesUseCase: userPreferencesUseCase,
            now: now
        )

        await viewModel.load()

        #expect(viewModel.guidanceSummary.badgeText == L10n.tr("profileRoutineGuidanceProgressCountFormat", 1, 2))
        #expect(viewModel.guidanceSummary.headline == L10n.tr("profileRoutineGuidanceBehindHeadlineFormat", L10n.tr("commonMilliliterFormat", 250)))
        #expect(
            viewModel.guidanceSummary.description ==
                L10n.tr(
                    "profileRoutineGuidanceUpcomingDescriptionFormat",
                    L10n.tr("profileRoutineGuidanceNextRoutineValueFormat", eveningRoutine.timeText, eveningRoutine.title),
                    1
                )
        )
        #expect(
            viewModel.guidanceSummary.footnote ==
                L10n.tr("profileRoutineGuidanceFootnoteDetailFormat", L10n.tr("commonMilliliterFormat", 2000), 2)
        )
        #expect(viewModel.guidanceSummary.tone == .behind)
        #expect(viewModel.guidanceSummary.metrics.count == 3)
        #expect(viewModel.guidanceSummary.metrics[0].value == L10n.tr("commonMilliliterFormat", 1000))
        #expect(viewModel.guidanceSummary.metrics[1].value == L10n.tr("commonMilliliterFormat", 750))
        #expect(viewModel.guidanceSummary.metrics[2].title == L10n.tr("profileRoutineGuidanceDifferenceTitle"))
        #expect(viewModel.guidanceSummary.metrics[2].detail == L10n.tr("profileRoutineGuidanceDifferenceBehindDetail"))
        #expect(
            viewModel.guidanceSummary.nextRoutineValueText ==
                L10n.tr("profileRoutineGuidanceNextRoutineValueFormat", eveningRoutine.timeText, eveningRoutine.title)
        )
        #expect(viewModel.guidanceSummary.remainingRoutineValueText == L10n.tr("profileRoutineGuidanceRemainingCountFormat", 1))
        #expect(viewModel.guidanceSummary.slots.map(\.status) == [.elapsed, .next])
    }

    @MainActor
    @Test("오늘에 해당하는 활성 루틴이 없으면 권장 섭취 안내는 빈 상태를 노출한다")
    func guidanceSummaryWithoutTodayRoutine() async {
        let routineUseCase = SpyRoutineUseCase()
        routineUseCase.routines = [
            HydrationRoutine(
                title: "주말 루틴",
                hour: 10,
                minute: 0,
                weekdays: [.saturday, .sunday],
                isEnabled: true
            )
        ]
        let viewModel = makeViewModel(routineUseCase: routineUseCase)

        await viewModel.load()

        #expect(viewModel.guidanceSummary.badgeText == L10n.tr("profileRoutineGuidanceNoScheduleBadge"))
        #expect(viewModel.guidanceSummary.headline == L10n.tr("profileRoutineGuidanceNoScheduleHeadline"))
        #expect(viewModel.guidanceSummary.metrics.isEmpty)
        #expect(viewModel.guidanceSummary.nextRoutineValueText == nil)
        #expect(viewModel.guidanceSummary.remainingRoutineValueText == nil)
        #expect(viewModel.guidanceSummary.slots.isEmpty)
    }

    @MainActor
    @Test("첫 루틴 전에는 다음 루틴과 예정 슬롯을 함께 안내한다")
    func guidanceSummaryBeforeFirstRoutine() async {
        let morningRoutine = HydrationRoutine(
            title: "오전 루틴",
            hour: 9,
            minute: 0,
            weekdays: [.monday],
            isEnabled: true
        )
        let eveningRoutine = HydrationRoutine(
            title: "오후 루틴",
            hour: 18,
            minute: 0,
            weekdays: [.monday],
            isEnabled: true
        )
        let routineUseCase = SpyRoutineUseCase()
        routineUseCase.routines = [morningRoutine, eveningRoutine]
        let now = makeDate(year: 2026, month: 3, day: 16, hour: 8, minute: 30)
        let viewModel = makeViewModel(routineUseCase: routineUseCase, now: now)

        await viewModel.load()

        #expect(viewModel.guidanceSummary.tone == .neutral)
        #expect(viewModel.guidanceSummary.headline == L10n.tr("profileRoutineGuidanceBeforeStartHeadline"))
        #expect(
            viewModel.guidanceSummary.description ==
                L10n.tr(
                    "profileRoutineGuidanceBeforeStartDescriptionFormat",
                    L10n.tr("profileRoutineGuidanceNextRoutineValueFormat", morningRoutine.timeText, morningRoutine.title),
                    2
                )
        )
        #expect(viewModel.guidanceSummary.metrics[2].detail == L10n.tr("profileRoutineGuidanceDifferencePendingDetail"))
        #expect(viewModel.guidanceSummary.slots.map(\.status) == [.next, .upcoming])
    }

    @MainActor
    @Test("오늘 루틴 시간이 모두 지나면 남은 루틴 없음 상태를 계산한다")
    func guidanceSummaryAfterAllRoutines() async {
        let routineUseCase = SpyRoutineUseCase()
        routineUseCase.routines = [
            HydrationRoutine(
                title: "오전 루틴",
                hour: 9,
                minute: 0,
                weekdays: [.monday],
                isEnabled: true
            ),
            HydrationRoutine(
                title: "오후 루틴",
                hour: 18,
                minute: 0,
                weekdays: [.monday],
                isEnabled: true
            )
        ]
        let now = makeDate(year: 2026, month: 3, day: 16, hour: 21, minute: 0)
        let viewModel = makeViewModel(routineUseCase: routineUseCase, now: now)

        await viewModel.load()

        #expect(viewModel.guidanceSummary.description == L10n.tr("profileRoutineGuidanceCompletedDescription"))
        #expect(viewModel.guidanceSummary.nextRoutineValueText == L10n.tr("profileRoutineGuidanceNextRoutineDoneValue"))
        #expect(viewModel.guidanceSummary.remainingRoutineValueText == L10n.tr("profileRoutineGuidanceRemainingCountFormat", 0))
        #expect(viewModel.guidanceSummary.slots.map(\.status) == [.elapsed, .elapsed])
    }
}

extension ProfileRoutineViewModelTests {
    @MainActor
    @Test("수분 조회 실패에도 저장된 루틴은 유지하고 재시도로 안내를 복구한다")
    func readFailurePreservesLocalRoutines() async {
        let water = SpyDrinkWaterUseCase()
        let routine = SpyRoutineUseCase()
        routine.routines = [HydrationRoutine(title: "아침", hour: 9, minute: 0, weekdays: [.monday], isEnabled: true)]
        let model = makeViewModel(routineUseCase: routine, drinkWaterUseCase: water)
        water.readError = CocoaError(.fileReadUnknown)
        await model.load()
        #expect(model.hasReadError)
        #expect(!model.hasLoadedHydration)
        #expect(model.displayedRoutines.count == 1)
        #expect(model.recommendationCards.isEmpty)
        water.readError = nil
        await model.load()
        #expect(!model.hasReadError)
        #expect(model.hasLoadedHydration)
    }

    @MainActor
    @Test("권한 확인부터 저장이 끝날 때까지 중복 저장을 차단한다")
    func repeatedSaveDuringAuthorization() async {
        let useCase = SpyRoutineUseCase()
        useCase.authorizationStatus = .authorized
        let model = makeViewModel(routineUseCase: useCase)
        model.presentCreateRoutine()
        model.editorDraft.title = "아침"
        useCase.onAuthorization = {
            #expect(model.isSaving)
            await model.saveDraft()
            await model.saveDraftWithoutNotifications()
            await model.requestDraftNotificationAuthorization()
        }

        await model.saveDraft()
        #expect(!model.isSaving)
        #expect(useCase.saveCount == 1)
        #expect(useCase.requestAuthorizationCallCount == 0)
    }

    @MainActor
    @Test("삭제 중인 행만 편집과 중복 삭제를 막고 완료 후 상태를 지운다")
    func repeatedDelete() async {
        let useCase = SpyRoutineUseCase()
        let routine = HydrationRoutine(title: "아침", hour: 8, minute: 0, weekdays: [.monday], isEnabled: true)
        useCase.routines = [routine]
        let model = makeViewModel(routineUseCase: useCase)
        await model.load()
        useCase.onDelete = {
            #expect(model.deletingIDs == [routine.id])
            model.presentEditRoutine(routine)
            #expect(!model.isEditorPresented)
            await model.deleteRoutine(routine)
        }

        await model.deleteRoutine(routine)
        #expect(model.deletingIDs.isEmpty)
        #expect(useCase.deleteCount == 1)
        #expect(model.displayedRoutines.isEmpty)
    }

    @MainActor
    @Test("삭제 실패 후 행 상태를 복원해 재시도할 수 있다")
    func retryFailedDelete() async {
        let useCase = SpyRoutineUseCase()
        let routine = HydrationRoutine(title: "아침", hour: 8, minute: 0, weekdays: [.monday], isEnabled: true)
        useCase.routines = [routine]
        let model = makeViewModel(routineUseCase: useCase)
        await model.load()

        useCase.deleteRoutineError = RoutineError.scheduleFailed
        await model.deleteRoutine(routine)
        #expect(model.deletingIDs.isEmpty)
        #expect(model.displayedRoutines == [routine])
        #expect(model.errorMessage == L10n.tr(
            "profileRoutineDeleteFailureFormat", L10n.tr("profileRoutineScheduleFailureAlertTitle")
        ))

        model.clearErrorMessage()
        useCase.deleteRoutineError = nil
        await model.deleteRoutine(routine)
        #expect(model.displayedRoutines.isEmpty)
        #expect(useCase.deleteCount == 2)
    }

    @MainActor
    @Test("루틴을 읽을 수 없으면 빈 상태와 추천·변경을 숨기고 재조회에 성공하면 해제한다")
    func failedRoutineReadAndRetry() async {
        let useCase = SpyRoutineUseCase()
        let recommendations = SpyRoutineRecommendationUseCase()
        let model = makeViewModel(routineUseCase: useCase, routineRecommendationUseCase: recommendations)
        useCase.readError = .corruptedData
        await model.load()
        #expect(model.hasRoutineReadError)
        #expect(model.summaryHeadline == L10n.tr("routineReadFailureTitle"))
        #expect(recommendations.fetchCallCount == 0)
        model.presentCreateRoutine()
        #expect(!model.isEditorPresented)

        let original = HydrationRoutine(title: "아침", hour: 8, minute: 0, weekdays: [.monday], isEnabled: false)
        useCase.routines = [original]
        useCase.readError = nil
        await model.load()
        #expect(!model.hasRoutineReadError)
        #expect(model.displayedRoutines == [original])
        #expect(recommendations.fetchCallCount == 1)

        model.presentEditRoutine(original)
        useCase.saveRoutineError = RoutineStorageError.unsupportedFormat
        await model.saveDraft()
        #expect(model.isEditorPresented)
        #expect(model.hasRoutineReadError)
        #expect(!model.canSaveDraft)
        await model.deleteRoutine(original)
        #expect(useCase.deleteCount == 0)
    }

    @MainActor
    @Test("복구 실패 후 재진입과 재시도에서 검증 완료 전까지 활성으로 표시하지 않는다")
    func recoveryAfterDelete() async {
        let useCase = SpyRoutineUseCase()
        let routine = HydrationRoutine(title: "아침", hour: 8, minute: 0, weekdays: [.monday], isEnabled: true)
        useCase.authorizationStatus = .authorized
        useCase.routines = [routine]
        let model = makeViewModel(routineUseCase: useCase)
        await model.load()
        useCase.deleteRoutineError = RoutineError.recoveryFailed(original: .cancellationFailed, rollback: .scheduleFailed)
        await model.deleteRoutine(routine)
        #expect(model.errorMessage?.contains(L10n.tr("profileRoutineCancellationFailed")) == true)
        #expect(model.summaryBadgeText == L10n.tr("profileRoutineRecoveryBadge"))
        #expect(model.needsAlarmRecovery)

        useCase.checkError = .verificationFailed
        let reopened = makeViewModel(routineUseCase: useCase)
        await reopened.load()
        #expect(reopened.needsAlarmRecovery)
        #expect(reopened.displayedRoutines == [routine])
        await reopened.recoverAlarms()
        #expect(reopened.needsAlarmRecovery)
        #expect(reopened.errorMessage == L10n.tr("profileRoutineVerificationFailed"))
        reopened.clearErrorMessage()
        useCase.checkError = nil
        await reopened.recoverAlarms()
        #expect(!reopened.needsAlarmRecovery)
        #expect(reopened.summaryBadgeText == L10n.tr("profileRoutineStatusActiveCountFormat", 1))
        #expect(useCase.checks == [false, false, true, true])
        #expect(useCase.deleteCount == 1)
    }

    @MainActor
    @Test("전체 비활성화 중 취소와 복구가 실패하면 편집 내용을 유지하고 재시도를 안내한다")
    func recoveryAfterDisabling() async {
        let useCase = SpyRoutineUseCase()
        let routine = HydrationRoutine(title: "아침", hour: 8, minute: 0, weekdays: [.monday], isEnabled: true)
        useCase.authorizationStatus = .authorized
        useCase.routines = [routine]
        let model = makeViewModel(routineUseCase: useCase)
        await model.load()
        model.presentEditRoutine(routine)
        model.editorDraft.isEnabled = false
        useCase.saveRoutineError = RoutineError.recoveryFailed(original: .cancellationFailed, rollback: .scheduleFailed)
        await model.saveDraft()
        #expect(model.needsAlarmRecovery)
        #expect(model.isEditorPresented)
        #expect(model.permissionPrompt == .scheduleFailure)
        #expect(model.permissionPromptMessage == L10n.tr("profileRoutineRecoveryDescription"))
        #expect(model.displayedRoutines == [routine])
        useCase.saveRoutineError = nil
        await model.saveDraft()
        #expect(!model.needsAlarmRecovery)
        #expect(!model.isEditorPresented)
        #expect(model.displayedRoutines.first?.isEnabled == false)
    }

    @MainActor
    @Test("권한이 필요한 경우 먼저 권한을 요청하고 승인 후 알람을 재확인한다")
    func permissionBeforeRecovery() async {
        let useCase = SpyRoutineUseCase()
        useCase.routines = [HydrationRoutine(title: "아침", hour: 8, minute: 0, weekdays: [.monday], isEnabled: true)]
        useCase.checkError = .permissionDenied
        let model = makeViewModel(routineUseCase: useCase)
        await model.load()
        #expect(model.needsAlarmPermission)
        #expect(model.summaryDescription == L10n.tr("profileRoutinePermissionPrompt"))
        useCase.checkError = nil
        await model.requestNotificationAuthorization()
        #expect(!model.needsAlarmPermission)
        #expect(!model.needsAlarmRecovery)
        #expect(useCase.checks == [false, false])
    }
}
