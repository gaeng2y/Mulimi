import AlarmKit
import CryptoKit
import Foundation
import LocalizationImplement
import RoutineModel
import SwiftUI

public protocol RoutineNotificationDataSource: Sendable {
    func authorizationStatus() async -> RoutineNotificationAuthorizationStatus
    func requestAuthorization() async throws -> RoutineNotificationAuthorizationStatus
    func matchesSchedule(for routines: [HydrationRoutine]) async throws -> Bool
    func scheduleNotifications(for routines: [HydrationRoutine]) async throws
}

struct RoutineAlarmSnapshot: Hashable {
    let id: UUID
    let schedule: Alarm.Schedule?
}

struct RoutineAlarmRequest {
    let routine: HydrationRoutine
    let weekday: RoutineWeekday

    var id: UUID {
        UUID(stableHashInput: "\(routine.id.uuidString).\(weekday.rawValue)")
    }

    var schedule: Alarm.Schedule {
        .relative(.init(
            time: .init(hour: routine.hour, minute: routine.minute),
            repeats: .weekly([weekday.localeWeekday])
        ))
    }
}

protocol RoutineAlarmManaging: Sendable {
    var authorizationState: AlarmManager.AuthorizationState { get }
    func requestAuthorization() async throws -> AlarmManager.AuthorizationState
    func alarms() throws -> [RoutineAlarmSnapshot]
    func cancel(id: UUID) throws
    func schedule(_ request: RoutineAlarmRequest) async throws
}

public final class RoutineNotificationDataSourceImpl: RoutineNotificationDataSource {
    private let manager: any RoutineAlarmManaging

    public convenience init(alarmManager: AlarmManager = .shared) {
        self.init(manager: SystemRoutineAlarmManager(alarmManager: alarmManager))
    }

    init(manager: any RoutineAlarmManaging) {
        self.manager = manager
    }

    public func authorizationStatus() async -> RoutineNotificationAuthorizationStatus {
        mapAuthorizationState(manager.authorizationState)
    }

    public func requestAuthorization() async throws -> RoutineNotificationAuthorizationStatus {
        mapAuthorizationState(try await manager.requestAuthorization())
    }

    public func matchesSchedule(for routines: [HydrationRoutine]) async throws -> Bool {
        let expected = requests(for: routines).map { RoutineAlarmSnapshot(id: $0.id, schedule: $0.schedule) }
        return try Set(currentAlarms()) == Set(expected)
    }

    public func scheduleNotifications(for routines: [HydrationRoutine]) async throws {
        try cancelExistingAlarms()
        for request in requests(for: routines) {
            do {
                try await manager.schedule(request)
            } catch {
                throw RoutineError.scheduleFailed
            }
        }
        guard try await matchesSchedule(for: routines) else {
            throw RoutineError.verificationFailed
        }
    }

    private func requests(for routines: [HydrationRoutine]) -> [RoutineAlarmRequest] {
        routines.filter(\.isEnabled).flatMap { routine in
            routine.weekdays.map { RoutineAlarmRequest(routine: routine, weekday: $0) }
        }
    }

    private func currentAlarms() throws -> [RoutineAlarmSnapshot] {
        do {
            return try manager.alarms()
        } catch {
            throw RoutineError.verificationFailed
        }
    }

    private func cancelExistingAlarms() throws {
        // Mulimi에서 AlarmKit을 사용하는 기능은 루틴뿐이다.
        let alarms = try currentAlarms()
        for alarm in alarms {
            do {
                try manager.cancel(id: alarm.id)
            } catch {
                // 조회 후 이미 사라진 알람만 취소 완료로 인정한다.
                guard let remaining = try? manager.alarms(),
                      !remaining.contains(where: { $0.id == alarm.id }) else {
                    throw RoutineError.cancellationFailed
                }
            }
        }
        if !alarms.isEmpty, try !currentAlarms().isEmpty {
            throw RoutineError.cancellationFailed
        }
    }

    private func mapAuthorizationState(
        _ state: AlarmManager.AuthorizationState
    ) -> RoutineNotificationAuthorizationStatus {
        switch state {
        case .notDetermined:
            return .notDetermined
        case .denied:
            return .denied
        case .authorized:
            return .authorized
        @unknown default:
            return .notDetermined
        }
    }
}

private struct SystemRoutineAlarmManager: RoutineAlarmManaging, @unchecked Sendable {
    private enum Constant {
        static let tintColor = Color.blue
        static let stopButtonSystemImageName = "drop.fill"
    }

    let alarmManager: AlarmManager

    var authorizationState: AlarmManager.AuthorizationState { alarmManager.authorizationState }

    func requestAuthorization() async throws -> AlarmManager.AuthorizationState {
        try await alarmManager.requestAuthorization()
    }

    func alarms() throws -> [RoutineAlarmSnapshot] {
        try alarmManager.alarms.map { RoutineAlarmSnapshot(id: $0.id, schedule: $0.schedule) }
    }

    func cancel(id: UUID) throws {
        try alarmManager.cancel(id: id)
    }

    func schedule(_ request: RoutineAlarmRequest) async throws {
        let configuration = AlarmManager.AlarmConfiguration.alarm(
            schedule: request.schedule,
            attributes: AlarmAttributes(
                presentation: alarmPresentation(for: request.routine),
                metadata: RoutineAlarmMetadata(routineID: request.routine.id, weekday: request.weekday),
                tintColor: Constant.tintColor
            )
        )
        _ = try await alarmManager.schedule(id: request.id, configuration: configuration)
    }

    private func alarmPresentation(for routine: HydrationRoutine) -> AlarmPresentation {
        let title = localizedStringResource(
            for: L10n.tr("routineNotificationBodyFormat", routine.title)
        )

        if #available(iOS 26.1, *) {
            return AlarmPresentation(alert: .init(title: title))
        }

        return AlarmPresentation(
            alert: .init(
                title: title,
                stopButton: AlarmButton(
                    text: localizedStringResource(for: L10n.tr("routineAlarmStopTitle")),
                    textColor: .white,
                    systemImageName: Constant.stopButtonSystemImageName
                )
            )
        )
    }

    private func localizedStringResource(for value: String) -> LocalizedStringResource {
        LocalizedStringResource(String.LocalizationValue(value))
    }
}

private struct RoutineAlarmMetadata: AlarmMetadata {
    let routineID: UUID
    let weekday: RoutineWeekday
}

private extension RoutineWeekday {
    var localeWeekday: Locale.Weekday {
        switch self {
        case .sunday:
            .sunday
        case .monday:
            .monday
        case .tuesday:
            .tuesday
        case .wednesday:
            .wednesday
        case .thursday:
            .thursday
        case .friday:
            .friday
        case .saturday:
            .saturday
        }
    }
}

private extension UUID {
    init(stableHashInput value: String) {
        let digest = Array(SHA256.hash(data: Data(value.utf8)))
        let uuid = uuid_t(
            digest[0],
            digest[1],
            digest[2],
            digest[3],
            digest[4],
            digest[5],
            digest[6],
            digest[7],
            digest[8],
            digest[9],
            digest[10],
            digest[11],
            digest[12],
            digest[13],
            digest[14],
            digest[15]
        )

        self = UUID(uuid: uuid)
    }
}
