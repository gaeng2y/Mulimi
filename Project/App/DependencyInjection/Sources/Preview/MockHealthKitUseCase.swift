//
//  MockHealthKitUseCase.swift
//  DependencyInjectionPreview
//
//  Created by Kyeongmo Yang on 9/17/25.
//

import AccountDomain
import ChallengeDomain
import MulimiAnalytics
import HydrationDomain
import RoutineDomain
import Foundation

public final class MockHealthKitUseCase: HealthKitUseCase, @unchecked Sendable {
    public var authorisationStatus: HealthKitAuthorizationStatus = .sharingAuthorized
    public var bodyProfile: BodyProfile = .empty

    public init() {}

    public func requestAuthorization() async throws {
        authorisationStatus = .sharingAuthorized
    }

    public func drinkWater() async throws {
        // Mock implementation - no actual HealthKit operation
    }

    public func reset() async throws {
        // Mock implementation - no actual HealthKit operation
    }

    public func fetchHistory(from startDate: Date, to endDate: Date) async throws -> [HydrationRecord] {
        // Return sample data for preview
        let calendar = Calendar.current
        let today = Date()

        return [-1, -3, -5].map { hours in
            HydrationRecord(
                id: UUID(),
                date: calendar.date(byAdding: .hour, value: hours, to: today) ?? today,
                mililiter: HydrationServing.defaultGlassML
            )
        }
    }

    public func fetchBodyProfile() async throws -> BodyProfile {
        bodyProfile
    }
}
