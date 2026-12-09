public protocol AppInfoProviding: Sendable {
    var appVersion: String { get }
    var appBuildNumber: String { get }
}
