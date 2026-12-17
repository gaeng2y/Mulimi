@testable import AccountImplement
import AccountTesting
import Foundation
import HydrationReminderTesting
import MulimiAnalyticsTesting
@testable import MulimiPlatformImplement
@testable import MulimiPlatformInterface
@testable import RoutineInterface
@testable import RoutineModel
import Testing

@Suite("SettingsViewModel Tests")
struct SettingsViewModelTests {
    private struct SpyWidgetTimelineReloader: WidgetTimelineReloading {
        let onReload: @Sendable () -> Void

        func reloadAllTimelines() {
            onReload()
        }
    }

    private final class SpyRoutineUseCase: RoutineUseCase, @unchecked Sendable {
        var routines: [HydrationRoutine]
        var failingID: UUID?
        var onFirstDelete: (@MainActor @Sendable () async -> Void)?
        var attemptedIDs: [UUID] = []

        init(routines: [HydrationRoutine] = []) {
            self.routines = routines
        }

        var readError: RoutineStorageError?

        func fetchRoutines() throws -> [HydrationRoutine] {
            if let readError { throw readError }
            return routines
        }

        func notificationAuthorizationStatus() async -> RoutineNotificationAuthorizationStatus { .authorized }
        func requestNotificationAuthorization() async throws -> RoutineNotificationAuthorizationStatus { .authorized }
        func saveRoutine(_ routine: HydrationRoutine) async throws {}

        func deleteRoutine(id: UUID) async throws {
            attemptedIDs.append(id)
            if let action = onFirstDelete {
                onFirstDelete = nil
                await action()
            }
            if id == failingID { throw MockError.deleteFailed }
            routines.removeAll { $0.id == id }
        }
    }

    private static func makeRoutines() -> [HydrationRoutine] {
        [
            HydrationRoutine(title: "아침", hour: 8, minute: 0, weekdays: [.monday], isEnabled: true),
            HydrationRoutine(title: "저녁", hour: 20, minute: 0, weekdays: [.friday], isEnabled: false)
        ]
    }

    private enum MockError: LocalizedError {
        case deleteFailed

        var errorDescription: String? {
            switch self {
            case .deleteFailed:
                return "delete-failed"
            }
        }
    }

    @MainActor
    @Test("초기화 시 사용자 설정 상태를 반영한다")
    func initializeState() {
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        userPreferencesUseCase.mainIconValue = .heart
        userPreferencesUseCase.dailyWaterLimitValue = 2100
        let signInUseCase = MockSignInUseCase()
        let appSession = AppSession(isAuthenticated: true)

        let viewModel = SettingsViewModel(
            userPreferencesUseCase: userPreferencesUseCase,
            signInUseCase: signInUseCase,
            hydrationReminderUseCase: MockHydrationReminderUseCase(),
            routineUseCase: SpyRoutineUseCase(),
            appSession: appSession,
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appInfoProvider: StaticAppInfoProvider(appVersion: "1.2.0", appBuildNumber: "15")
        )

        #expect(viewModel.currentMainIcon == .heart)
        #expect(viewModel.currentDailyWaterLimit == 2100)
        #expect(viewModel.appVersion == "1.2.0")
        #expect(viewModel.appBuildNumber == "15")
        #expect(userPreferencesUseCase.getMainIconCallCount == 1)
        #expect(userPreferencesUseCase.getDailyWaterLimitCallCount == 1)
    }

    @MainActor
    @Test("setMainIcon는 상태와 UseCase를 함께 갱신한다")
    func setMainIcon() {
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        final class ReloadCounter: @unchecked Sendable {
            var count = 0
        }
        let counter = ReloadCounter()
        let viewModel = SettingsViewModel(
            userPreferencesUseCase: userPreferencesUseCase,
            signInUseCase: MockSignInUseCase(),
            hydrationReminderUseCase: MockHydrationReminderUseCase(),
            routineUseCase: SpyRoutineUseCase(),
            appSession: AppSession(),
            widgetTimelineReloader: SpyWidgetTimelineReloader {
                counter.count += 1
            },
            appInfoProvider: StaticAppInfoProvider(appVersion: "1.2.0", appBuildNumber: "15")
        )

        viewModel.setMainIcon(.cloud)

        #expect(viewModel.currentMainIcon == .cloud)
        #expect(userPreferencesUseCase.setMainIconCallCount == 1)
        #expect(userPreferencesUseCase.capturedMainIcon == .cloud)
        #expect(counter.count == 1)
    }

    @MainActor
    @Test("dailyWaterLimit setter는 상태와 UseCase를 함께 갱신한다")
    func setDailyWaterLimit() {
        let userPreferencesUseCase = MockUserPreferencesUseCase()
        final class ReloadCounter: @unchecked Sendable {
            var count = 0
        }
        let counter = ReloadCounter()
        let analytics = MockAnalyticsUseCase()
        let viewModel = SettingsViewModel(
            userPreferencesUseCase: userPreferencesUseCase,
            signInUseCase: MockSignInUseCase(),
            hydrationReminderUseCase: MockHydrationReminderUseCase(),
            routineUseCase: SpyRoutineUseCase(),
            appSession: AppSession(),
            widgetTimelineReloader: SpyWidgetTimelineReloader {
                counter.count += 1
            },
            appInfoProvider: StaticAppInfoProvider(appVersion: "1.2.0", appBuildNumber: "15"),
            analyticsUseCase: analytics
        )

        viewModel.dailyWaterLimit = 2750

        #expect(viewModel.currentDailyWaterLimit == 2750)
        #expect(userPreferencesUseCase.setDailyWaterLimitCallCount == 1)
        #expect(userPreferencesUseCase.capturedDailyWaterLimit == 2750)
        #expect(counter.count == 1)
        #expect(analytics.trackedEvents.map(\.name) == ["daily_goal_changed"])
        #expect(analytics.trackedEvents.first?.parameters.keys.sorted() == ["source"])
    }

    @MainActor
    @Test("requestWithdrawal/cancelWithdrawal은 확인 상태를 토글한다")
    func withdrawalRequestAndCancel() {
        let routines = SpyRoutineUseCase(routines: Self.makeRoutines())
        let signIn = MockSignInUseCase()
        let reminders = MockHydrationReminderUseCase()
        let viewModel = SettingsViewModel(
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            signInUseCase: signIn,
            hydrationReminderUseCase: reminders,
            routineUseCase: routines,
            appSession: AppSession(),
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appInfoProvider: StaticAppInfoProvider(appVersion: "1.2.0", appBuildNumber: "15")
        )

        viewModel.requestWithdrawal()
        #expect(viewModel.showWithdrawalConfirmation == true)

        viewModel.withdrawalError = "temporary-error"
        viewModel.cancelWithdrawal()
        #expect(routines.attemptedIDs.isEmpty)
        #expect(signIn.deleteAccountCallCount == 0)
        #expect(reminders.cancelRemindersCallCount == 0)
        #expect(viewModel.showWithdrawalConfirmation == false)
        #expect(viewModel.withdrawalError == nil)
    }

    @MainActor
    @Test("confirmWithdrawal 성공 시 인증 상태를 false로 전환한다")
    func confirmWithdrawalSuccess() async {
        let signInUseCase = MockSignInUseCase()
        signInUseCase.isAuthenticatedValue = true
        let analyticsUseCase = MockAnalyticsUseCase()
        let hydrationReminderUseCase = MockHydrationReminderUseCase()
        let routineUseCase = SpyRoutineUseCase(routines: Self.makeRoutines())
        let appSession = AppSession(isAuthenticated: true)
        let viewModel = SettingsViewModel(
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            signInUseCase: signInUseCase,
            hydrationReminderUseCase: hydrationReminderUseCase,
            routineUseCase: routineUseCase,
            appSession: appSession,
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appInfoProvider: StaticAppInfoProvider(appVersion: "1.2.0", appBuildNumber: "15"),
            analyticsUseCase: analyticsUseCase
        )
        viewModel.requestWithdrawal()

        routineUseCase.onFirstDelete = { await viewModel.confirmWithdrawal() }
        await viewModel.confirmWithdrawal()
        await viewModel.confirmWithdrawal()

        #expect(routineUseCase.routines.isEmpty)
        #expect(signInUseCase.deleteAccountCallCount == 1)
        #expect(hydrationReminderUseCase.cancelRemindersCallCount == 1)
        #expect(analyticsUseCase.resetCallCount == 1)
        #expect(viewModel.isWithdrawing == false)
        #expect(viewModel.showWithdrawalConfirmation == false)
        #expect(viewModel.withdrawalError == nil)
        #expect(appSession.isAuthenticated == false)
    }

    @MainActor
    @Test("confirmWithdrawal 실패 시 에러를 노출하고 인증 상태를 유지한다")
    func confirmWithdrawalFailure() async {
        let signInUseCase = MockSignInUseCase()
        signInUseCase.deleteAccountError = MockError.deleteFailed
        let hydrationReminderUseCase = MockHydrationReminderUseCase()
        let routineUseCase = SpyRoutineUseCase()
        let appSession = AppSession(isAuthenticated: true)
        let viewModel = SettingsViewModel(
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            signInUseCase: signInUseCase,
            hydrationReminderUseCase: hydrationReminderUseCase,
            routineUseCase: routineUseCase,
            appSession: appSession,
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appInfoProvider: StaticAppInfoProvider(appVersion: "1.2.0", appBuildNumber: "15")
        )
        viewModel.requestWithdrawal()

        await viewModel.confirmWithdrawal()

        #expect(signInUseCase.deleteAccountCallCount == 1)
        #expect(hydrationReminderUseCase.cancelRemindersCallCount == 0)
        #expect(viewModel.isWithdrawing == false)
        #expect(viewModel.showWithdrawalConfirmation == true)
        #expect(viewModel.withdrawalError?.contains(MockError.deleteFailed.localizedDescription) == true)
        #expect(viewModel.withdrawalError != MockError.deleteFailed.localizedDescription)
        #expect(appSession.isAuthenticated == true)
    }

    @MainActor
    @Test("루틴 조회 실패 시 계정과 알림을 유지하고 재조회 성공 후에만 탈퇴한다")
    func withdrawalReadFailure() async {
        let signIn = MockSignInUseCase()
        let reminders = MockHydrationReminderUseCase()
        let routines = SpyRoutineUseCase(routines: Self.makeRoutines())
        let session = AppSession(isAuthenticated: true)
        let model = SettingsViewModel(
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            signInUseCase: signIn,
            hydrationReminderUseCase: reminders,
            routineUseCase: routines,
            appSession: session,
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appInfoProvider: StaticAppInfoProvider(appVersion: "1.2.0", appBuildNumber: "15")
        )
        routines.readError = .corruptedData
        model.requestWithdrawal()
        await model.confirmWithdrawal()
        #expect(model.withdrawalError != nil)
        #expect(routines.attemptedIDs.isEmpty)
        #expect(signIn.deleteAccountCallCount == 0)
        #expect(reminders.cancelRemindersCallCount == 0)
        #expect(session.isAuthenticated)
        routines.readError = nil
        await model.confirmWithdrawal()
        #expect(routines.routines.isEmpty)
        #expect(signIn.deleteAccountCallCount == 1)
    }

    @MainActor
    @Test("루틴 정리에 실패하면 계정을 유지하고 재시도로 탈퇴를 마친다")
    func confirmWithdrawalRoutineFailureKeepsAccountUntilRetry() async {
        let signInUseCase = MockSignInUseCase()
        let hydrationReminderUseCase = MockHydrationReminderUseCase()
        let routineUseCase = SpyRoutineUseCase(routines: Self.makeRoutines())
        let ids = routineUseCase.routines.map(\.id)
        routineUseCase.failingID = ids[1]
        let appSession = AppSession(isAuthenticated: true)
        let viewModel = SettingsViewModel(
            userPreferencesUseCase: MockUserPreferencesUseCase(),
            signInUseCase: signInUseCase,
            hydrationReminderUseCase: hydrationReminderUseCase,
            routineUseCase: routineUseCase,
            appSession: appSession,
            widgetTimelineReloader: NoOpWidgetTimelineReloader(),
            appInfoProvider: StaticAppInfoProvider(appVersion: "1.2.0", appBuildNumber: "15")
        )
        viewModel.requestWithdrawal()

        await viewModel.confirmWithdrawal()

        #expect(routineUseCase.routines.map(\.id) == [ids[1]])
        #expect(signInUseCase.deleteAccountCallCount == 0)
        #expect(hydrationReminderUseCase.cancelRemindersCallCount == 0)
        #expect(viewModel.withdrawalError?.contains(MockError.deleteFailed.localizedDescription) == true)
        #expect(viewModel.withdrawalError?.components(separatedBy: "1").count == 3)
        #expect(appSession.isAuthenticated == true)

        routineUseCase.failingID = nil
        await viewModel.confirmWithdrawal()

        #expect(routineUseCase.routines.isEmpty)
        #expect(routineUseCase.attemptedIDs == [ids[0], ids[1], ids[1]])
        #expect(signInUseCase.deleteAccountCallCount == 1)
        #expect(appSession.isAuthenticated == false)
    }
}
