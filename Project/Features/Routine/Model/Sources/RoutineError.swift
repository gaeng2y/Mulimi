import Foundation

public enum RoutineError: Error, Equatable {
    case permissionDenied
    case cancellationFailed
    case scheduleFailed
    case storageFailed
    case verificationFailed
    indirect case recoveryFailed(original: RoutineError, rollback: RoutineError)
}

public enum RoutineStorageError: Error, Equatable {
    case corruptedData
    case unsupportedFormat
    case writeFailed
}
