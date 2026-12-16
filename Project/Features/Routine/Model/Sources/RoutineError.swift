import Foundation

public enum RoutineError: Error, Equatable {
    case permissionDenied
    case scheduleFailed
}

public enum RoutineStorageError: Error, Equatable {
    case corruptedData
    case unsupportedFormat
    case writeFailed
}
