import Foundation
@testable import RoutineImplement
import RoutineModel
import Testing

@Suite("RoutineRepositoryImpl Tests")
struct RoutineRepositoryImplTests {
    private enum TestError: Error {
        case scheduleFailed
    }

    private final class SpyRoutineStorageDataSource: RoutineStorageDataSource, @unchecked Sendable {
        var routines: [HydrationRoutine] = []
        private(set) var savedRoutines: [HydrationRoutine] = []

        func fetchRoutines() -> [HydrationRoutine]? {
            routines
        }

        func saveRoutines(_ routines: [HydrationRoutine]) {
            self.routines = routines
            savedRoutines = routines
        }
    }

    private final class SpyRoutineNotificationDataSource: RoutineNotificationDataSource, @unchecked Sendable {
        var authorizationStatusValue: RoutineNotificationAuthorizationStatus = .notDetermined
        var requestAuthorizationResult: Result<RoutineNotificationAuthorizationStatus, Error> = .success(.authorized)
        var scheduleResults: [Result<Void, Error>] = []
        private(set) var scheduledRoutines: [HydrationRoutine] = []
        private(set) var scheduledRoutineBatches: [[HydrationRoutine]] = []
        private(set) var requestAuthorizationCallCount = 0

        func authorizationStatus() async -> RoutineNotificationAuthorizationStatus {
            authorizationStatusValue
        }

        func requestAuthorization() async throws -> RoutineNotificationAuthorizationStatus {
            requestAuthorizationCallCount += 1
            switch requestAuthorizationResult {
            case .success(let status):
                authorizationStatusValue = status
                return status
            case .failure(let error):
                throw error
            }
        }

        func scheduleNotifications(for routines: [HydrationRoutine]) async throws {
            scheduledRoutineBatches.append(routines)
            let result = scheduleResults.isEmpty ? .success(()) : scheduleResults.removeFirst()

            switch result {
            case .success:
                scheduledRoutines = routines
            case .failure(let error):
                throw error
            }
        }
    }

    @Test("저장 키 미설정과 정상 빈 배열을 구분하고 기존 JSON 형식으로 왕복한다")
    func missingEmptyAndStored() throws {
        let suite = "RoutineStorage." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let storage = RoutineStorageDataSourceImpl(userDefaults: defaults)
        let repository = RoutineRepositoryImpl(
            storageDataSource: storage, notificationDataSource: SpyRoutineNotificationDataSource()
        )
        #expect(try storage.fetchRoutines() == nil)
        #expect(try repository.fetchRoutines().isEmpty)
        #expect(defaults.object(forKey: "hydrationRoutines") == nil)
        defaults.set(Data("[]".utf8), forKey: "hydrationRoutines")
        #expect(try storage.fetchRoutines() == [])
        let routine = HydrationRoutine(title: "아침", hour: 8, minute: 0, weekdays: [.monday], isEnabled: true)
        try storage.saveRoutines([routine])
        let data = try #require(defaults.data(forKey: "hydrationRoutines"))
        #expect(try JSONDecoder().decode([HydrationRoutine].self, from: data) == [routine])
        #expect(try repository.fetchRoutines() == [routine])
    }

    @Test("손상되거나 지원하지 않는 데이터는 읽기와 모든 변경을 차단하고 예약을 호출하지 않는다",
          arguments: ["[{", "", "{}", "[{}]", "null", "wrong-type"])
    func unreadableStorage(input: String) async throws {
        let suite = "RoutineStorage." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let key = "hydrationRoutines"
        let bytes = Data(input.utf8)
        if input == "wrong-type" {
            defaults.set("[]", forKey: key)
        } else {
            defaults.set(bytes, forKey: key)
        }
        let storage = RoutineStorageDataSourceImpl(userDefaults: defaults)
        let alarms = SpyRoutineNotificationDataSource()
        alarms.authorizationStatusValue = .authorized
        let repository = RoutineRepositoryImpl(storageDataSource: storage, notificationDataSource: alarms)
        let failure: RoutineStorageError = input.isEmpty || input == "[{" ? .corruptedData : .unsupportedFormat
        let draft = HydrationRoutine(title: "새 루틴", hour: 9, minute: 0, weekdays: [.monday], isEnabled: false)
        var edited = draft
        edited.isEnabled = true
        edited.hour = 10
        #expect(throws: failure) { try storage.fetchRoutines() }
        #expect(throws: failure) { try repository.fetchRoutines() }
        #expect(throws: failure) { try storage.saveRoutines([]) }
        await #expect(throws: failure) { try await repository.saveRoutine(draft) }
        await #expect(throws: failure) { try await repository.saveRoutine(edited) }
        await #expect(throws: failure) { try await repository.deleteRoutine(id: draft.id) }
        #expect(alarms.scheduledRoutineBatches.isEmpty)
        if input == "wrong-type" {
            #expect(defaults.string(forKey: key) == "[]")
        } else {
            #expect(defaults.data(forKey: key) == bytes)
        }

        defaults.set(try JSONEncoder().encode([draft]), forKey: key)
        try await repository.saveRoutine(edited)
        #expect(try repository.fetchRoutines() == [edited])
        #expect(alarms.scheduledRoutineBatches == [[edited]])
    }

    @Test("saveRoutine는 권한이 허용된 활성 루틴을 저장하고 스케줄링한다")
    func saveRoutineSchedulesAuthorizedRoutine() async throws {
        let storage = SpyRoutineStorageDataSource()
        let notification = SpyRoutineNotificationDataSource()
        notification.authorizationStatusValue = .authorized
        let repository = RoutineRepositoryImpl(
            storageDataSource: storage,
            notificationDataSource: notification
        )
        let routine = HydrationRoutine(
            title: "오전 루틴",
            hour: 9,
            minute: 0,
            weekdays: [.monday, .friday],
            isEnabled: true
        )

        try await repository.saveRoutine(routine)

        #expect(notification.requestAuthorizationCallCount == 0)
        #expect(storage.savedRoutines == [routine])
        #expect(notification.scheduledRoutines == [routine])
    }

    @Test("saveRoutine는 스케줄 성공 후 저장소를 갱신한다")
    func saveRoutineCommitsStorageAfterScheduleSucceeds() async throws {
        let storage = SpyRoutineStorageDataSource()
        let notification = SpyRoutineNotificationDataSource()
        notification.authorizationStatusValue = .authorized
        let repository = RoutineRepositoryImpl(
            storageDataSource: storage,
            notificationDataSource: notification
        )
        let routine = HydrationRoutine(
            title: "오전 루틴",
            hour: 9,
            minute: 0,
            weekdays: [.monday, .friday],
            isEnabled: true
        )

        try await repository.saveRoutine(routine)

        #expect(notification.scheduledRoutineBatches == [[routine]])
        #expect(storage.savedRoutines == [routine])
    }

    @Test("saveRoutine는 스케줄 실패 시 저장소를 바꾸지 않고 이전 스케줄을 복구한다")
    func saveRoutineScheduleFailureKeepsStorageAndRollsBackSchedule() async {
        let existingRoutine = HydrationRoutine(
            title: "오전 루틴",
            hour: 9,
            minute: 0,
            weekdays: [.monday],
            isEnabled: true
        )
        let newRoutine = HydrationRoutine(
            title: "오후 루틴",
            hour: 15,
            minute: 0,
            weekdays: [.wednesday],
            isEnabled: true
        )
        let storage = SpyRoutineStorageDataSource()
        storage.routines = [existingRoutine]
        let notification = SpyRoutineNotificationDataSource()
        notification.authorizationStatusValue = .authorized
        notification.scheduleResults = [.failure(TestError.scheduleFailed), .success(())]
        let repository = RoutineRepositoryImpl(
            storageDataSource: storage,
            notificationDataSource: notification
        )

        await #expect(throws: RoutineError.scheduleFailed) {
            try await repository.saveRoutine(newRoutine)
        }

        #expect(storage.routines == [existingRoutine])
        #expect(storage.savedRoutines.isEmpty)
        #expect(notification.scheduledRoutineBatches == [[existingRoutine, newRoutine], [existingRoutine]])
        #expect(notification.scheduledRoutines == [existingRoutine])
    }

    @Test("saveRoutine는 수정 스케줄 실패 시 기존 루틴을 유지한다")
    func updateRoutineScheduleFailureKeepsPreviousRoutine() async {
        let existingRoutine = HydrationRoutine(
            title: "오전 루틴",
            hour: 9,
            minute: 0,
            weekdays: [.monday],
            isEnabled: true
        )
        var updatedRoutine = existingRoutine
        updatedRoutine.title = "변경된 루틴"
        updatedRoutine.hour = 10
        let storage = SpyRoutineStorageDataSource()
        storage.routines = [existingRoutine]
        let notification = SpyRoutineNotificationDataSource()
        notification.authorizationStatusValue = .authorized
        notification.scheduleResults = [.failure(TestError.scheduleFailed), .success(())]
        let repository = RoutineRepositoryImpl(
            storageDataSource: storage,
            notificationDataSource: notification
        )

        await #expect(throws: RoutineError.scheduleFailed) {
            try await repository.saveRoutine(updatedRoutine)
        }

        #expect(storage.routines == [existingRoutine])
        #expect(storage.savedRoutines.isEmpty)
        #expect(notification.scheduledRoutineBatches == [[updatedRoutine], [existingRoutine]])
        #expect(notification.scheduledRoutines == [existingRoutine])
    }

    @Test("saveRoutine는 권한이 거부된 활성 루틴을 저장하지 않고 에러를 던진다")
    func saveRoutineDeniedPermission() async {
        let storage = SpyRoutineStorageDataSource()
        let notification = SpyRoutineNotificationDataSource()
        notification.authorizationStatusValue = .denied
        let repository = RoutineRepositoryImpl(
            storageDataSource: storage,
            notificationDataSource: notification
        )
        let routine = HydrationRoutine(
            title: "점심 루틴",
            hour: 12,
            minute: 0,
            weekdays: [.monday, .tuesday],
            isEnabled: true
        )

        await #expect(throws: RoutineError.permissionDenied) {
            try await repository.saveRoutine(routine)
        }

        #expect(storage.savedRoutines.isEmpty)
        #expect(notification.scheduledRoutines.isEmpty)
    }

    @Test("saveRoutine는 권한이 미정인 활성 루틴을 저장하지 않고 에러를 던진다")
    func saveRoutineNotDeterminedPermission() async {
        let storage = SpyRoutineStorageDataSource()
        let notification = SpyRoutineNotificationDataSource()
        notification.authorizationStatusValue = .notDetermined
        let repository = RoutineRepositoryImpl(
            storageDataSource: storage,
            notificationDataSource: notification
        )
        let routine = HydrationRoutine(
            title: "오후 루틴",
            hour: 15,
            minute: 0,
            weekdays: [.wednesday],
            isEnabled: true
        )

        await #expect(throws: RoutineError.permissionDenied) {
            try await repository.saveRoutine(routine)
        }

        #expect(notification.requestAuthorizationCallCount == 0)
        #expect(storage.savedRoutines.isEmpty)
        #expect(notification.scheduledRoutines.isEmpty)
    }

    @Test("deleteRoutine는 저장소와 스케줄을 함께 갱신한다")
    func deleteRoutineUpdatesStorageAndSchedule() async throws {
        let storage = SpyRoutineStorageDataSource()
        let notification = SpyRoutineNotificationDataSource()
        let remainingRoutine = HydrationRoutine(
            title: "저녁 루틴",
            hour: 18,
            minute: 0,
            weekdays: [.monday, .wednesday],
            isEnabled: true
        )
        let removedRoutine = HydrationRoutine(
            title: "아침 루틴",
            hour: 8,
            minute: 0,
            weekdays: [.tuesday],
            isEnabled: true
        )
        storage.routines = [removedRoutine, remainingRoutine]

        let repository = RoutineRepositoryImpl(
            storageDataSource: storage,
            notificationDataSource: notification
        )

        try await repository.deleteRoutine(id: removedRoutine.id)

        #expect(storage.savedRoutines == [remainingRoutine])
        #expect(notification.scheduledRoutines == [remainingRoutine])
    }

    @Test("deleteRoutine는 스케줄 실패 시 저장소를 바꾸지 않고 이전 스케줄을 복구한다")
    func deleteRoutineScheduleFailureKeepsStorageAndRollsBackSchedule() async {
        let remainingRoutine = HydrationRoutine(
            title: "저녁 루틴",
            hour: 18,
            minute: 0,
            weekdays: [.monday, .wednesday],
            isEnabled: true
        )
        let removedRoutine = HydrationRoutine(
            title: "아침 루틴",
            hour: 8,
            minute: 0,
            weekdays: [.tuesday],
            isEnabled: true
        )
        let storage = SpyRoutineStorageDataSource()
        storage.routines = [removedRoutine, remainingRoutine]
        let notification = SpyRoutineNotificationDataSource()
        notification.scheduleResults = [.failure(TestError.scheduleFailed), .success(())]
        let repository = RoutineRepositoryImpl(
            storageDataSource: storage,
            notificationDataSource: notification
        )

        await #expect(throws: RoutineError.scheduleFailed) {
            try await repository.deleteRoutine(id: removedRoutine.id)
        }

        #expect(storage.routines == [removedRoutine, remainingRoutine])
        #expect(storage.savedRoutines.isEmpty)
        #expect(notification.scheduledRoutineBatches == [[remainingRoutine], [removedRoutine, remainingRoutine]])
        #expect(notification.scheduledRoutines == [removedRoutine, remainingRoutine])
    }
}

@Suite("루틴 변경 순서")
struct RoutineMutationTests {
    private actor AlarmScheduler: RoutineNotificationDataSource {
        private let scenario: Scenario
        private var resumeScheduling: CheckedContinuation<Void, Never>?
        private(set) var attempts: [[HydrationRoutine]] = []
        private(set) var active: [HydrationRoutine] = []
        let paused = AsyncStream<Void>.makeStream()

        init(scenario: Scenario) {
            self.scenario = scenario
        }

        func authorizationStatus() async -> RoutineNotificationAuthorizationStatus { .authorized }
        func requestAuthorization() async throws -> RoutineNotificationAuthorizationStatus { .authorized }

        func scheduleNotifications(for routines: [HydrationRoutine]) async throws {
            attempts.append(routines)
            let attempt = attempts.count

            // Hold the initial schedule, or its rollback if the first attempt failed.
            if attempt == (scenario == .rollback ? 2 : 1) {
                await withCheckedContinuation { continuation in
                    resumeScheduling = continuation
                    paused.continuation.yield()
                }
            }
            if scenario.failsScheduling && attempt == 1 { throw RoutineError.scheduleFailed }
            active = routines
        }

        func resume() {
            resumeScheduling?.resume()
            resumeScheduling = nil
        }
    }

    enum Scenario: CaseIterable {
        case twoDeletes, createDelete, editDelete, consecutiveSaves, scheduleFailure, rollback

        var failsScheduling: Bool {
            self == .scheduleFailure || self == .rollback
        }
    }

    @Test("예약 중 손상된 값도 덮어쓰지 않고 이전 알람을 복구한다")
    func corruptedWhileScheduling() async throws {
        let suite = "RoutineStorage." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let storage = RoutineStorageDataSourceImpl(userDefaults: defaults)
        let alarms = AlarmScheduler(scenario: .editDelete)
        let repository = RoutineRepositoryImpl(storageDataSource: storage, notificationDataSource: alarms)
        let original = makeRoutine("아침", hour: 8)
        try storage.saveRoutines([original])
        var changed = original
        changed.hour = 10
        let save = Task { try await repository.saveRoutine(changed) }
        var pauses = alarms.paused.stream.makeAsyncIterator()
        await pauses.next()
        let bytes = Data("[".utf8)
        defaults.set(bytes, forKey: "hydrationRoutines")
        await alarms.resume()
        await #expect(throws: RoutineStorageError.corruptedData) { try await save.value }
        #expect(defaults.data(forKey: "hydrationRoutines") == bytes)
        #expect(await alarms.active == [original])
    }

    @Test("겹친 변경은 직전 저장 또는 복구가 끝난 목록을 사용한다", arguments: Scenario.allCases)
    func overlappingChanges(_ scenario: Scenario) async throws {
        let suite = "RoutineMutationTests." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let storage = RoutineStorageDataSourceImpl(userDefaults: defaults)
        let alarms = AlarmScheduler(scenario: scenario)
        let repository = RoutineRepositoryImpl(storageDataSource: storage, notificationDataSource: alarms)
        let firstCaller = RoutineUseCaseImpl(repository: repository)
        let secondCaller = RoutineUseCaseImpl(repository: repository)
        let a = makeRoutine("A", hour: 8)
        let b = makeRoutine("B", hour: 9)
        let c = makeRoutine("C", hour: 10)
        let d = makeRoutine("D", hour: 11)
        let edited = HydrationRoutine(
            id: a.id, title: "A 수정", hour: 8, minute: 0, weekdays: [.monday], isEnabled: true
        )
        try storage.saveRoutines([a, b, c])

        let first = Task {
            switch scenario {
            case .twoDeletes, .scheduleFailure, .rollback: try await firstCaller.deleteRoutine(id: a.id)
            case .createDelete, .consecutiveSaves: try await firstCaller.saveRoutine(d)
            case .editDelete: try await firstCaller.saveRoutine(edited)
            }
        }
        var pauses = alarms.paused.stream.makeAsyncIterator()
        await pauses.next()
        #expect(try storage.fetchRoutines() == [a, b, c])

        let second = Task.immediate {
            if scenario == .consecutiveSaves {
                try await secondCaller.saveRoutine(edited)
            } else {
                try await secondCaller.deleteRoutine(id: b.id)
            }
        }
        await alarms.resume()
        if scenario.failsScheduling {
            await #expect(throws: RoutineError.scheduleFailed) { try await first.value }
        } else {
            try await first.value
        }
        try await second.value

        let expected: [HydrationRoutine] = switch scenario {
        case .twoDeletes: [c]
        case .createDelete: [a, c, d]
        case .editDelete: [edited, c]
        case .consecutiveSaves: [edited, b, c, d]
        case .scheduleFailure, .rollback: [a, c]
        }
        #expect(try storage.fetchRoutines() == expected)
        #expect(await alarms.active == expected)
        if scenario.failsScheduling {
            #expect(await alarms.attempts == [[b, c], [a, b, c], [a, c]])
        }
    }

    private func makeRoutine(_ title: String, hour: Int) -> HydrationRoutine {
        HydrationRoutine(title: title, hour: hour, minute: 0, weekdays: [.monday], isEnabled: true)
    }
}
