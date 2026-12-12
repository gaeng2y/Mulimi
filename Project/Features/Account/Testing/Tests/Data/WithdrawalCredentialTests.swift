@testable import AccountImplement
import AccountModel
import Testing

@Suite("탈퇴 로그인 정보 정리")
struct WithdrawalCredentialTests {
    private enum DeleteError: Error { case unavailable }

    private final class Keychain: KeyChainDataSource, @unchecked Sendable {
        var keys = Set(TokenProperty.allCases)
        var unavailable: TokenProperty? = .email

        func validateToken() -> Bool { keys.contains(.accessToken) }
        func save(property: TokenProperty, value: String) { keys.insert(property) }
        func load(property: TokenProperty) -> String { keys.contains(property) ? property.rawValue : "" }

        func delete(property: TokenProperty) throws {
            if property == unavailable { throw DeleteError.unavailable }
            keys.remove(property)
        }
    }

    @Test("일부 인증 정보 삭제 실패 후 로그인 상태를 유지하고 재시도로 마친다")
    func retryClearsRemainingCredentials() async throws {
        let keychain = Keychain()
        let repository = AuthenticationRepositoryImpl(
            appleSignInDataSource: AppleSignInDataSourceImpl(),
            keyChainDataSource: keychain
        )

        await #expect(throws: DeleteError.unavailable) {
            try await repository.deleteAccount()
        }
        #expect(repository.isAuthenticated)
        #expect(keychain.keys.contains(.email))
        #expect(!keychain.keys.contains(.nickname))

        keychain.unavailable = nil
        try await repository.deleteAccount()
        #expect(keychain.keys.isEmpty)
        #expect(!repository.isAuthenticated)
    }
}
