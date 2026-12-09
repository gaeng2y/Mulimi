//
//  DrinkWaterUseCaseImpl.swift
//  HydrationDomain
//
//  Created by Kyeongmo Yang on 7/19/25.
//  Copyright © 2025 gaeng2y. All rights reserved.
//

import Foundation
import HydrationInterface
import HydrationModel

public struct DrinkWaterUseCaseImpl: DrinkWaterUseCase {
    private let repository: DrinkWaterRepository

    public init(repository: DrinkWaterRepository) {
        self.repository = repository
    }

    public var currentWaterIntakeML: Double {
        get async throws {
            try await repository.currentWaterIntakeML
        }
    }

    public func waterIntakeForLogging() async throws -> Double {
        try await repository.waterIntakeForLogging()
    }

    public func hydrationEvents(on date: Date) async throws -> [HydrationEvent] {
        try await repository.hydrationEvents(on: date)
    }

    public func hydrationEvents(in interval: DateInterval) async throws -> [HydrationEvent] {
        try await repository.hydrationEvents(in: interval)
    }

    public func migrateLegacyDataIfNeeded() async {
        await repository.migrateLegacyDataIfNeeded()
    }

    @discardableResult
    public func drinkWater() async -> HydrationWriteResult {
        await drinkWater(volumeML: HydrationServing.defaultGlassVolumeML)
    }

    @discardableResult
    public func drinkWater(volumeML: Int, idempotencyKey: String? = nil) async -> HydrationWriteResult {
        await repository.drinkWater(volumeML: volumeML, idempotencyKey: idempotencyKey)
    }

    public func deleteHydrationEvent(id: UUID) async -> Bool {
        await repository.deleteHydrationEvent(id: id)
    }

    @discardableResult
    public func reset() async -> HydrationWriteResult {
        await repository.reset()
    }
}
