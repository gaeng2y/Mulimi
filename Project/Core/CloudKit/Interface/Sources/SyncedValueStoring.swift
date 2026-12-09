public protocol SyncedValueStoring: Sendable {
    func double(forKey key: String, default defaultValue: Double) -> Double
    func setDouble(_ value: Double, forKey key: String)
}
