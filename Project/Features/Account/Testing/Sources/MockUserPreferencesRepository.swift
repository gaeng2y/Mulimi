//
//  MockUserPreferencesRepository.swift
//  FeatureDomainTests
//
//  Created by Kyeongmo Yang on 7/25/25.
//  Copyright © 2025 gaeng2y. All rights reserved.
//

import AccountInterface
import AccountModel

public final class MockUserPreferencesRepository: UserPreferencesRepository, @unchecked Sendable {
    public init() {}

    private var _mainIcon: MainIcon = .default
    private var _dailyWaterLimit: Double = 2000.0
    private var _hasCompletedOnboarding = false

    // Call tracking properties
    public private(set) var getMainIconCallCount = 0
    public private(set) var setMainIconCallCount = 0
    public private(set) var getDailyWaterLimitCallCount = 0
    public private(set) var setDailyWaterLimitCallCount = 0
    public private(set) var hasCompletedOnboardingCallCount = 0
    public private(set) var setHasCompletedOnboardingCallCount = 0

    // Captured values for verification
    public private(set) var capturedMainIcon: MainIcon?
    public private(set) var capturedDailyWaterLimit: Double?
    public private(set) var capturedHasCompletedOnboarding: Bool?

    public func getMainIcon() -> MainIcon {
        getMainIconCallCount += 1
        return _mainIcon
    }

    public func setMainIcon(_ icon: MainIcon) {
        setMainIconCallCount += 1
        capturedMainIcon = icon
        _mainIcon = icon
    }

    public func getDailyWaterLimit() -> Double {
        getDailyWaterLimitCallCount += 1
        return _dailyWaterLimit
    }

    public func setDailyWaterLimit(_ limit: Double) {
        setDailyWaterLimitCallCount += 1
        capturedDailyWaterLimit = limit
        _dailyWaterLimit = limit
    }

    public func hasCompletedOnboarding() -> Bool {
        hasCompletedOnboardingCallCount += 1
        return _hasCompletedOnboarding
    }

    public func setHasCompletedOnboarding(_ completed: Bool) {
        setHasCompletedOnboardingCallCount += 1
        capturedHasCompletedOnboarding = completed
        _hasCompletedOnboarding = completed
    }

    // MARK: - Test Helper Methods

    public func resetCallCounts() {
        getMainIconCallCount = 0
        setMainIconCallCount = 0
        getDailyWaterLimitCallCount = 0
        setDailyWaterLimitCallCount = 0
        hasCompletedOnboardingCallCount = 0
        setHasCompletedOnboardingCallCount = 0
    }

    public func resetCapturedValues() {
        capturedMainIcon = nil
        capturedDailyWaterLimit = nil
        capturedHasCompletedOnboarding = nil
    }

    public func resetToDefaults() {
        _mainIcon = .default
        _dailyWaterLimit = 2000.0
        _hasCompletedOnboarding = false
        resetCallCounts()
        resetCapturedValues()
    }
}
