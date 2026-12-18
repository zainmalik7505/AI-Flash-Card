//
//  RegisterView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import SwiftUI

// WHY does RegisterView receive the ViewModel instead of the container?
// It's navigated to from LoginView which already owns the ViewModel.
// Sharing one ViewModel between Login and Register means the email
// field pre-fills if the user types their email then taps Sign Up.

struct RegisterView: View {
    @Bindable var viewModel: AuthenticationViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: DSSpacing.xl) {
                headerSection
                formSection
                actionSection
            }
            .padding(.horizontal, DSSpacing.lg)
            .padding(.top, DSSpacing.lg)
        }
        .navigationTitle("Create Account")
        .navigationBarTitleDisplayMode(.large)
        .alert(
            "Registration Failed",
            isPresented: $viewModel.showError,
            presenting: viewModel.error
        ) { _ in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error.errorDescription ?? "An error occurred.")
        }
    }

    private var headerSection: some View {
        Text("Create your account to start studying smarter.")
            .font(DSTypography.body)
            .foregroundStyle(DSColors.textSecondary)
            .multilineTextAlignment(.center)
    }

    private var formSection: some View {
        VStack(spacing: DSSpacing.md) {
            DSTextField(
                title: "Full Name",
                placeholder: "Your name",
                text: $viewModel.displayName
            )
            DSTextField(
                title: "Email",
                placeholder: "you@example.com",
                text: $viewModel.email,
                keyboardType: .emailAddress
            )
            DSTextField(
                title: "Password",
                placeholder: "Min. 8 characters",
                text: $viewModel.password,
                isSecure: true
            )
            DSTextField(
                title: "Confirm Password",
                placeholder: "Repeat password",
                text: $viewModel.confirmPassword,
                isSecure: true
            )

            // Inline password match feedback
            if !viewModel.confirmPassword.isEmpty &&
               viewModel.password != viewModel.confirmPassword {
                HStack {
                    Image(systemName: "xmark.circle.fill")
                    Text("Passwords don't match")
                }
                .font(DSTypography.caption)
                .foregroundStyle(DSColors.error)
            }
        }
    }

    private var actionSection: some View {
        DSButton(
            title: "Create Account",
            style: .primary,
            isLoading: viewModel.isLoading,
            isDisabled: !viewModel.isRegisterFormValid
        ) {
            Task { await viewModel.register() }
        }
    }
}
