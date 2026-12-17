//
//  AuthenticationViewModel.swift
//  AccountPresentation
//
//  Created by Kyeongmo Yang on 11/23/25.
//  Copyright © 2025 gaeng2y. All rights reserved.
//

import AccountInterface
import Foundation
import MulimiAnalyticsInterface
import Observation

@Observable
public final class AuthenticationViewModel {
    public var isLoading: Bool = false
    public var errorMessage: String?

    private let signInUseCase: SignInUseCase
    private let analyticsUseCase: AnalyticsUseCase
    private let appSession: AppSession

    public var isAuthenticated: Bool {
        appSession.isAuthenticated
    }

    public init(
        signInUseCase: SignInUseCase,
        appSession: AppSession,
        analyticsUseCase: AnalyticsUseCase = NoOpAnalyticsUseCase()
    ) {
        self.signInUseCase = signInUseCase
        self.analyticsUseCase = analyticsUseCase
        self.appSession = appSession
        checkAuthenticationStatus()
    }

    public func checkAuthenticationStatus() {
        appSession.isAuthenticated = signInUseCase.isAuthenticated
    }

    @MainActor
    public func signInWithApple() async {
        isLoading = true
        errorMessage = nil

        do {
            _ = try await signInUseCase.signInWithApple()
            appSession.isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    public func signOut() {
        signInUseCase.signOut()
        analyticsUseCase.reset()
        appSession.isAuthenticated = false
    }
}
