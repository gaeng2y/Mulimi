//
//  MockAuthenticationRepository.swift
//  FeatureDomainTests
//
//  Created by Codex on 3/11/26.
//

import AccountInterface
import AccountModel
import Foundation

public final class MockAuthenticationRepository: AuthenticationRepository, @unchecked Sendable {
    public init() {}

    public var isAuthenticatedValue: Bool = false

    public private(set) var signInWithAppleCallCount = 0
    public private(set) var signOutCallCount = 0
    public private(set) var deleteAccountCallCount = 0

    public var signInError: Error?
    public var deleteAccountError: Error?
    public var signInCredentialToReturn = UserCredential(
        userIdentifier: "mock-user-id",
        email: "mock@example.com",
        name: "Mock User"
    )

    public var isAuthenticated: Bool {
        isAuthenticatedValue
    }

    public func currentUserCredential() -> UserCredential? {
        isAuthenticated ? signInCredentialToReturn : nil
    }

    public func signInWithApple() async throws -> UserCredential {
        signInWithAppleCallCount += 1

        if let signInError {
            throw signInError
        }

        isAuthenticatedValue = true
        return signInCredentialToReturn
    }

    public func signOut() {
        signOutCallCount += 1
        isAuthenticatedValue = false
    }

    public func deleteAccount() async throws {
        deleteAccountCallCount += 1

        if let deleteAccountError {
            throw deleteAccountError
        }

        isAuthenticatedValue = false
    }
}
