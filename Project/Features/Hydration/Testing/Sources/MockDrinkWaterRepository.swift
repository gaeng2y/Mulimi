//
//  MockDrinkWaterRepository.swift
//  FeatureDomainTests
//
//  Created by Kyeongmo Yang on 7/25/25.
//  Copyright © 2025 gaeng2y. All rights reserved.
//

import Foundation
import HydrationInterface
import HydrationModel

public final class MockDrinkWaterRepository: DrinkWaterRepository, @unchecked Sendable {
    public init() {}

    public var readError: Error?
    public var readErrorAfterWrite: Error?
    public var failingEventDate: Date?
    public var loggingReadError: Error?
    public var recordedIdempotencyKeys: [String?] = []

    private var currentWaterIntakeMLValue = 0.0
    private var _events: [HydrationEvent] = []

    // Call tracking properties
    public private(set) var drinkWaterCallCount = 0
    public private(set) var resetCallCount = 0
    public private(set) var hydrationEventsCallCount = 0
    public private(set) var hydrationEventsInIntervalCallCount = 0
    public private(set) var migrateCallCount = 0
    public private(set) var deleteHydrationEventCallCount = 0
    public private(set) var recordedVolumesML: [Int] = []
    public private(set) var deletedHydrationEventIDs: [UUID] = []
    public var drinkWaterResult: HydrationWriteResult = .success
    public var resetResult: HydrationWriteResult = .success

    public var currentWaterIntakeML: Double {
        get async throws {
            if let readError { throw readError }
            return currentWaterIntakeMLValue
        }
    }

    public func waterIntakeForLogging() async throws -> Double {
        if let loggingReadError { throw loggingReadError }
        return try await currentWaterIntakeML
    }

    public func hydrationEvents(on date: Date) async throws -> [HydrationEvent] {
        if let readError { throw readError }
        if let failingEventDate, Calendar.current.isDate(date, inSameDayAs: failingEventDate) {
            throw CocoaError(.fileReadUnknown)
        }
        hydrationEventsCallCount += 1
        return _events.filter { Calendar.autoupdatingCurrent.isDate($0.consumedAt, inSameDayAs: date) }
    }

    public func hydrationEvents(in interval: DateInterval) async throws -> [HydrationEvent] {
        if let readError { throw readError }
        hydrationEventsInIntervalCallCount += 1
        return _events.filter {
            interval.contains($0.consumedAt)
        }
    }

    public func migrateLegacyDataIfNeeded() async {
        migrateCallCount += 1
    }

    @discardableResult
    public func drinkWater() async -> HydrationWriteResult {
        await drinkWater(volumeML: HydrationServing.defaultGlassVolumeML)
    }

    @discardableResult
    public func drinkWater(volumeML: Int, idempotencyKey: String? = nil) async -> HydrationWriteResult {
        drinkWaterCallCount += 1
        recordedVolumesML.append(volumeML)
        recordedIdempotencyKeys.append(idempotencyKey)
        guard drinkWaterResult.isSuccess else {
            return drinkWaterResult
        }

        currentWaterIntakeMLValue += Double(volumeML)
        _events.append(
            HydrationEvent(
                id: UUID(),
                consumedAt: .now,
                volumeML: volumeML
            )
        )
        readError = readErrorAfterWrite
        return drinkWaterResult
    }

    @discardableResult
    public func reset() async -> HydrationWriteResult {
        resetCallCount += 1
        guard resetResult.isSuccess else {
            return resetResult
        }

        currentWaterIntakeMLValue = 0
        _events.removeAll()
        readError = readErrorAfterWrite
        return resetResult
    }

    public func deleteHydrationEvent(id: UUID) async -> Bool {
        deleteHydrationEventCallCount += 1
        deletedHydrationEventIDs.append(id)

        guard let index = _events.firstIndex(where: { $0.id == id && $0.isOwnedByCurrentApp }) else {
            return false
        }

        let event = _events.remove(at: index)
        currentWaterIntakeMLValue = max(currentWaterIntakeMLValue - Double(event.volumeML), 0)
        return true
    }

    // Test helper methods
    public func setCurrentWaterIntakeML(_ value: Double) {
        currentWaterIntakeMLValue = value
    }

    public func setHydrationEvents(_ events: [HydrationEvent]) {
        _events = events
        currentWaterIntakeMLValue = events.reduce(0) { $0 + Double($1.volumeML) }
    }

    public func resetCallCounts() {
        drinkWaterCallCount = 0
        resetCallCount = 0
        hydrationEventsCallCount = 0
        hydrationEventsInIntervalCallCount = 0
        migrateCallCount = 0
        deleteHydrationEventCallCount = 0
        recordedVolumesML = []
        deletedHydrationEventIDs = []
        drinkWaterResult = .success
        resetResult = .success
    }
}
