//
//  MockHealthKitRepository.swift
//  FeatureDomainTests
//
//  Created by Kyeongmo Yang on 7/25/25.
//  Copyright © 2025 gaeng2y. All rights reserved.
//

import Foundation
import HydrationInterface
import HydrationModel
import Synchronization

public final class MockHealthKitRepository: HealthKitRepository, @unchecked Sendable {
    public init() {}

    private var _authorizationStatus: HealthKitAuthorizationStatus = .notDetermined
    private var _hydrationRecords: [HydrationRecord] = []
    private var _bodyProfile: BodyProfile = .empty

    // Call tracking properties
    private let drinkWaterCalls = Mutex(0)
    public private(set) var requestAuthorizationCallCount = 0
    public private(set) var resetCallCount = 0
    public private(set) var fetchHistoryCallCount = 0
    public private(set) var fetchBodyProfileCallCount = 0

    public var drinkWaterCallCount: Int {
        drinkWaterCalls.withLock { $0 }
    }

    // Error simulation properties
    public var shouldThrowAuthorizationError = false
    public var shouldThrowDrinkWaterError = false
    public var shouldThrowResetError = false
    public var shouldThrowFetchHistoryError = false
    public var shouldThrowFetchBodyProfileError = false
    public var authorizationErrorToThrow: HealthKitError = .permissionDenied
    public var drinkWaterErrorToThrow: HealthKitError = .healthKitInternalError
    public var resetErrorToThrow: HealthKitError = .healthKitInternalError
    public var fetchHistoryErrorToThrow: HealthKitError = .healthKitInternalError
    public var fetchBodyProfileErrorToThrow: HealthKitError = .healthKitInternalError

    // Captured parameters for verification
    public private(set) var capturedStartDate: Date?
    public private(set) var capturedEndDate: Date?

    public var authorisationStatus: HealthKitAuthorizationStatus {
        _authorizationStatus
    }

    public func requestAuthorization() async throws {
        requestAuthorizationCallCount += 1

        if shouldThrowAuthorizationError {
            throw authorizationErrorToThrow
        }

        // 성공 시 권한 상태를 변경
        _authorizationStatus = .sharingAuthorized
    }

    public func drinkWater() async throws {
        drinkWaterCalls.withLock { $0 += 1 }

        if shouldThrowDrinkWaterError {
            throw drinkWaterErrorToThrow
        }

        // 권한이 없으면 에러 발생
        if _authorizationStatus != .sharingAuthorized {
            throw HealthKitError.permissionDenied
        }
    }

    public func reset() async throws {
        resetCallCount += 1

        if shouldThrowResetError {
            throw resetErrorToThrow
        }

        // 권한이 없으면 에러 발생
        if _authorizationStatus != .sharingAuthorized {
            throw HealthKitError.permissionDenied
        }
    }

    public func fetchHistory(from startDate: Date, to endDate: Date) async throws -> [HydrationRecord] {
        fetchHistoryCallCount += 1
        capturedStartDate = startDate
        capturedEndDate = endDate

        if shouldThrowFetchHistoryError {
            throw fetchHistoryErrorToThrow
        }

        // 권한이 없으면 에러 발생
        if _authorizationStatus != .sharingAuthorized {
            throw HealthKitError.permissionDenied
        }

        // 날짜 범위 내의 기록만 필터링하여 반환
        return _hydrationRecords.filter { record in
            record.date >= startDate && record.date <= endDate
        }.sorted { $0.date < $1.date }
    }

    public func fetchBodyProfile() async throws -> BodyProfile {
        fetchBodyProfileCallCount += 1

        if shouldThrowFetchBodyProfileError {
            throw fetchBodyProfileErrorToThrow
        }

        if _authorizationStatus != .sharingAuthorized {
            throw HealthKitError.permissionDenied
        }

        return _bodyProfile
    }

    // MARK: - Test Helper Methods

    public func setAuthorizationStatus(_ status: HealthKitAuthorizationStatus) {
        _authorizationStatus = status
    }

    public func resetCallCounts() {
        requestAuthorizationCallCount = 0
        drinkWaterCalls.withLock { $0 = 0 }
        resetCallCount = 0
        fetchHistoryCallCount = 0
        fetchBodyProfileCallCount = 0
    }

    public func resetErrorFlags() {
        shouldThrowAuthorizationError = false
        shouldThrowDrinkWaterError = false
        shouldThrowResetError = false
        shouldThrowFetchHistoryError = false
        shouldThrowFetchBodyProfileError = false
    }

    public func resetCapturedValues() {
        capturedStartDate = nil
        capturedEndDate = nil
    }

    public func simulateAuthorizationDenied() {
        _authorizationStatus = .sharingDenied
    }

    public func simulateAuthorizationSuccess() {
        _authorizationStatus = .sharingAuthorized
    }

    public func setHydrationRecords(_ records: [HydrationRecord]) {
        _hydrationRecords = records
    }

    public func setBodyProfile(_ profile: BodyProfile) {
        _bodyProfile = profile
    }

    public func addHydrationRecord(_ record: HydrationRecord) {
        _hydrationRecords.append(record)
    }

    public func clearHydrationRecords() {
        _hydrationRecords.removeAll()
    }
}
