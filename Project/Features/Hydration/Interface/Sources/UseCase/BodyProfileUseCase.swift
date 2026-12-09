//
//  BodyProfileUseCase.swift
//  HydrationDomain
//
//  Created by Codex on 3/30/26.
//

import Foundation
import HydrationModel

public protocol BodyProfileUseCase: Sendable {
    func loadBodyProfile() async -> BodyProfileSnapshot
    func requestHealthKitSync() async throws -> BodyProfileSnapshot
}
