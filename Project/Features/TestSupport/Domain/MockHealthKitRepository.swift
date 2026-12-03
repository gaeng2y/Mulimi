//
//  MockHealthKitRepository.swift
//  FeatureDomainTests
//
//  Created by Kyeongmo Yang on 7/25/25.
//  Copyright © 2025 gaeng2y. All rights reserved.
//

import HydrationDomain
import Foundation
import Synchronization

final class MockHealthKitRepository: HealthKitRepository, @unchecked Sendable {
    private var _authorizationStatus: HealthKitAuthorizationStatus = .notDetermined
    private var _hydrationRecords: [HydrationRecord] = []
    private var _bodyProfile: BodyProfile = .empty

    // Call tracking properties
    private let drinkWaterCalls = Mutex(0)
    private(set) var requestAuthorizationCallCount = 0
    private(set) var resetCallCount = 0
    private(set) var fetchHistoryCallCount = 0
    private(set) var fetchBodyProfileCallCount = 0

    var drinkWaterCallCount: Int {
        drinkWaterCalls.withLock { $0 }
    }

    // Error simulation properties
    var shouldThrowAuthorizationError = false
    var shouldThrowDrinkWaterError = false
    var shouldThrowResetError = false
    var shouldThrowFetchHistoryError = false
    var shouldThrowFetchBodyProfileError = false
    var authorizationErrorToThrow: HealthKitError = .permissionDenied
    var drinkWaterErrorToThrow: HealthKitError = .healthKitInternalError
    var resetErrorToThrow: HealthKitError = .healthKitInternalError
    var fetchHistoryErrorToThrow: HealthKitError = .healthKitInternalError
    var fetchBodyProfileErrorToThrow: HealthKitError = .healthKitInternalError

    // Captured parameters for verification
    private(set) var capturedStartDate: Date?
    private(set) var capturedEndDate: Date?

    var authorisationStatus: HealthKitAuthorizationStatus {
        _authorizationStatus
    }

    func requestAuthorization() async throws {
        requestAuthorizationCallCount += 1

        if shouldThrowAuthorizationError {
            throw authorizationErrorToThrow
        }

        // 성공 시 권한 상태를 변경
        _authorizationStatus = .sharingAuthorized
    }

    func drinkWater() async throws {
        drinkWaterCalls.withLock { $0 += 1 }

        if shouldThrowDrinkWaterError {
            throw drinkWaterErrorToThrow
        }

        // 권한이 없으면 에러 발생
        if _authorizationStatus != .sharingAuthorized {
            throw HealthKitError.permissionDenied
        }
    }

    func reset() async throws {
        resetCallCount += 1

        if shouldThrowResetError {
            throw resetErrorToThrow
        }

        // 권한이 없으면 에러 발생
        if _authorizationStatus != .sharingAuthorized {
            throw HealthKitError.permissionDenied
        }
    }

    func fetchHistory(from startDate: Date, to endDate: Date) async throws -> [HydrationRecord] {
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

    func fetchBodyProfile() async throws -> BodyProfile {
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

    func setAuthorizationStatus(_ status: HealthKitAuthorizationStatus) {
        _authorizationStatus = status
    }

    func resetCallCounts() {
        requestAuthorizationCallCount = 0
        drinkWaterCalls.withLock { $0 = 0 }
        resetCallCount = 0
        fetchHistoryCallCount = 0
        fetchBodyProfileCallCount = 0
    }

    func resetErrorFlags() {
        shouldThrowAuthorizationError = false
        shouldThrowDrinkWaterError = false
        shouldThrowResetError = false
        shouldThrowFetchHistoryError = false
        shouldThrowFetchBodyProfileError = false
    }

    func resetCapturedValues() {
        capturedStartDate = nil
        capturedEndDate = nil
    }

    func simulateAuthorizationDenied() {
        _authorizationStatus = .sharingDenied
    }

    func simulateAuthorizationSuccess() {
        _authorizationStatus = .sharingAuthorized
    }

    func setHydrationRecords(_ records: [HydrationRecord]) {
        _hydrationRecords = records
    }

    func setBodyProfile(_ profile: BodyProfile) {
        _bodyProfile = profile
    }

    func addHydrationRecord(_ record: HydrationRecord) {
        _hydrationRecords.append(record)
    }

    func clearHydrationRecords() {
        _hydrationRecords.removeAll()
    }
}
