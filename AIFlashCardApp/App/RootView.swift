//
//  RootView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

//App/AppRouter

import SwiftUI

// WHY AppRouter at the root?
// It decides whether to show the auth flow or the main app
// based on login state. This keeps LoginView and HomeView
// from needing to know about each other.

@Observable
final class RootViewModel {
    var currentUser: User?
    var isLoading = true
    private let authRepository: any AuthRepository

    init(authRepository: any AuthRepository) {
        self.authRepository = authRepository
    }

    func startObservingAuth() async {
        isLoading = false
        for await user in authRepository.authStateStream() {
            currentUser = user
        }
    }
}

struct RootView: View {
    private let container: AppContainer
    @State private var viewModel: RootViewModel

    init(container: AppContainer) {
        self.container = container
        _viewModel = State(initialValue: RootViewModel(
            authRepository: container.authRepository
        ))
    }

    var body: some View {
        Group {
            if viewModel.isLoading {
                DSLoadingView()
            } else if viewModel.currentUser != nil {
                MainTabView(container: container)
                    .transition(.opacity)
            } else {
                LoginView(container: container)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.currentUser?.id)
        .task { await viewModel.startObservingAuth() }
    }
}
