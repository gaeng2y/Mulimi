//
//  HydrationGoalRecommendationRepository.swift
//  HydrationDomain
//
//  Created by Codex on 3/30/26.
//

import Foundation
import HydrationModel

public protocol HydrationGoalRecommendationRepository: Sendable {
    func availability() -> HydrationGoalRecommendationUnavailableReason?
    func generateRecommendation(
        for input: HydrationGoalRecommendationInput
    ) async throws -> HydrationGoalRecommendation
}
