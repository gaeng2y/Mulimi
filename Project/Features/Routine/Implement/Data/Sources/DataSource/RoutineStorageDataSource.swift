import Foundation
import RoutineModel
import UtilsImplement

public protocol RoutineStorageDataSource: Sendable {
    func fetchRoutines() throws -> [HydrationRoutine]?
    func saveRoutines(_ routines: [HydrationRoutine]) throws
}

public final class RoutineStorageDataSourceImpl: RoutineStorageDataSource, @unchecked Sendable {
    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults) {
        self.userDefaults = userDefaults
    }

    public func fetchRoutines() throws -> [HydrationRoutine]? {
        guard let value = userDefaults.object(forKey: .hydrationRoutines) else { return nil }
        guard let data = value as? Data else { throw RoutineStorageError.unsupportedFormat }

        do {
            return try decoder.decode([HydrationRoutine].self, from: data)
        } catch {
            // 유효한 JSON이지만 현재 모델로 읽을 수 없는 형식과 깨진 JSON을 구분한다.
            guard (try? JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)) != nil else {
                throw RoutineStorageError.corruptedData
            }
            throw RoutineStorageError.unsupportedFormat
        }
    }

    public func saveRoutines(_ routines: [HydrationRoutine]) throws {
        // 알람 예약을 기다리는 동안 저장값이 바뀌었을 수도 있다.
        _ = try fetchRoutines()
        guard let data = try? encoder.encode(routines) else {
            throw RoutineStorageError.writeFailed
        }
        userDefaults.set(data, forKey: .hydrationRoutines)
        guard userDefaults.data(forKey: .hydrationRoutines) == data else {
            throw RoutineStorageError.writeFailed
        }
    }
}
