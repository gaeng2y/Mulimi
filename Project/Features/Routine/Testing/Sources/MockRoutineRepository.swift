import Foundation
import RoutineInterface
import RoutineModel

public final class MockRoutineRepository: RoutineRepository, @unchecked Sendable {
    public init() {}

    public var readError: RoutineStorageError?
    public var routines: [HydrationRoutine] = []
    public var authorizationStatus: RoutineNotificationAuthorizationStatus = .notDetermined
    public var requestAuthorizationResult: Result<RoutineNotificationAuthorizationStatus, Error> = .success(.authorized)
    public var saveRoutineCallCount = 0
    public var deleteRoutineCallCount = 0
    public var capturedRoutine: HydrationRoutine?
    public var capturedDeletedRoutineID: UUID?

    public func fetchRoutines() throws -> [HydrationRoutine] {
        if let readError { throw readError }
        return routines
    }

    public func checkAlarmSchedule(repair: Bool) async throws {}

    public func notificationAuthorizationStatus() async -> RoutineNotificationAuthorizationStatus {
        authorizationStatus
    }

    public func requestNotificationAuthorization() async throws -> RoutineNotificationAuthorizationStatus {
        switch requestAuthorizationResult {
        case .success(let status):
            authorizationStatus = status
            return status
        case .failure(let error):
            throw error
        }
    }

    public func saveRoutine(_ routine: HydrationRoutine) async throws {
        saveRoutineCallCount += 1
        capturedRoutine = routine
        if let index = routines.firstIndex(where: { $0.id == routine.id }) {
            routines[index] = routine
        } else {
            routines.append(routine)
        }
    }

    public func deleteRoutine(id: UUID) async throws {
        deleteRoutineCallCount += 1
        capturedDeletedRoutineID = id
        routines.removeAll { $0.id == id }
    }
}
