//
//  AuthenticationRepository.swift
//  AccountDomain
//
//  Created by Kyeongmo Yang on 11/23/25.
//  Copyright © 2025 gaeng2y. All rights reserved.
//

import AccountModel
import Foundation

public protocol AuthenticationRepository: Sendable {
    var isAuthenticated: Bool { get }

    func currentUserCredential() -> UserCredential?
    func signInWithApple() async throws -> UserCredential
    func signOut()
    func deleteAccount() async throws
}

public extension AuthenticationRepository {
    func currentUserCredential() -> UserCredential? { nil }
}
