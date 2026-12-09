import AccountInterface
import AccountModel
import Foundation

public final class MockSignInUseCase: SignInUseCase, @unchecked Sendable {
    public init() {}

    public var isAuthenticatedValue: Bool = false

    public var signInWithAppleCallCount: Int = 0
    public var signOutCallCount: Int = 0
    public var deleteAccountCallCount: Int = 0

    public var signInError: Error?
    public var deleteAccountError: Error?
    public var currentCredential: UserCredential?
    public var signInCredentialToReturn = UserCredential(
        userIdentifier: "mock-user-id",
        email: nil,
        name: nil
    )

    public var isAuthenticated: Bool {
        isAuthenticatedValue
    }

    public func currentUserCredential() -> UserCredential? {
        currentCredential
    }

    public func signInWithApple() async throws -> UserCredential {
        signInWithAppleCallCount += 1
        if let signInError {
            throw signInError
        }
        isAuthenticatedValue = true
        currentCredential = signInCredentialToReturn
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
