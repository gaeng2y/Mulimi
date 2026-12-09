import AccountInterface
import AccountModel

public final class MockUserPreferencesUseCase: UserPreferencesUseCase, @unchecked Sendable {
    public init() {}

    public var mainIconValue: MainIcon = .default
    public var dailyWaterLimitValue: Double = 2000
    public var hasCompletedOnboardingValue = false

    public private(set) var getMainIconCallCount = 0
    public private(set) var setMainIconCallCount = 0
    public private(set) var getDailyWaterLimitCallCount = 0
    public private(set) var setDailyWaterLimitCallCount = 0
    public private(set) var hasCompletedOnboardingCallCount = 0
    public private(set) var setHasCompletedOnboardingCallCount = 0

    public private(set) var capturedMainIcon: MainIcon?
    public private(set) var capturedDailyWaterLimit: Double?
    public private(set) var capturedHasCompletedOnboarding: Bool?

    public func getMainIcon() -> MainIcon {
        getMainIconCallCount += 1
        return mainIconValue
    }

    public func setMainIcon(_ icon: MainIcon) {
        setMainIconCallCount += 1
        capturedMainIcon = icon
        mainIconValue = icon
    }

    public func getDailyWaterLimit() -> Double {
        getDailyWaterLimitCallCount += 1
        return dailyWaterLimitValue
    }

    public func setDailyWaterLimit(_ limit: Double) {
        setDailyWaterLimitCallCount += 1
        capturedDailyWaterLimit = limit
        dailyWaterLimitValue = limit
    }

    public func hasCompletedOnboarding() -> Bool {
        hasCompletedOnboardingCallCount += 1
        return hasCompletedOnboardingValue
    }

    public func setHasCompletedOnboarding(_ completed: Bool) {
        setHasCompletedOnboardingCallCount += 1
        capturedHasCompletedOnboarding = completed
        hasCompletedOnboardingValue = completed
    }

}
