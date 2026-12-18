//
//  LoginView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import SwiftUI

struct LoginView: View {
    @State private var viewModel: AuthenticationViewModel
    @State private var showRegister = false
    
    init(container: AppContainer) {
        _viewModel = State(initialValue: AuthenticationViewModel(
            loginUseCase: container.loginUseCase,
            registerUseCase: container.registerUseCase,
            logoutUseCase: container.logoutUseCase
        ))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DSSpacing.xl) {
                    headerSection
                    formSection
                    actionSection
                    footerSection
                }
                .padding(.horizontal, DSSpacing.lg)
                .padding(.top, DSSpacing.xxl)
            }
            .navigationDestination(isPresented: $showRegister) {
                RegisterView(viewModel: viewModel)
            }
        }
        .alert(
            "Sign In Failed",
            isPresented: $viewModel.showError,
            presenting: viewModel.error
        ) { _ in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error.errorDescription ?? "An error occurred.")
        }
    }
    
    // MARK: - Sections
    
    private var headerSection: some View {
        VStack(spacing: DSSpacing.sm) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 56))
                .foregroundStyle(DSColors.primary)
            
            Text("AI Flashcards")
                .font(DSTypography.title)
                .foregroundStyle(DSColors.textPrimary)
            
            Text("Learn smarter with AI-powered study tools")
                .font(DSTypography.body)
                .foregroundStyle(DSColors.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var formSection: some View {
        VStack(spacing: DSSpacing.md) {
            DSTextField(
                title: "Email",
                placeholder: "you@example.com",
                text: $viewModel.email,
                keyboardType: .emailAddress
            )
            DSTextField(
                title: "Password",
                placeholder: "••••••••",
                text: $viewModel.password,
                isSecure: true
            )
        }
    }
    
    private var actionSection: some View {
        DSButton(
            title: "Sign In",
            style: .primary,
            isLoading: viewModel.isLoading,
            isDisabled: !viewModel.isLoginFormValid
        ) {
            Task { await viewModel.login() }
        }
    }
    
    private var footerSection: some View {
        HStack {
            Text("Don't have an account?")
                .font(DSTypography.caption)
                .foregroundStyle(DSColors.textSecondary)
            Button("Sign Up") {
                viewModel.clearFields()
                showRegister = true
            }
            .font(DSTypography.caption.weight(.semibold))
            .foregroundStyle(DSColors.primary)
        }
    }
}
