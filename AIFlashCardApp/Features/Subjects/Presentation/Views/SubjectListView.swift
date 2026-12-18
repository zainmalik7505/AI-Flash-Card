//
//  SubjectListView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct SubjectListView: View {
    @State private var viewModel: SubjectViewModel
    @Environment(AppRouter.self) private var router
    private let container: AppContainer

    init(router: AppRouter, container: AppContainer) {
        self.container = container
        _viewModel = State(initialValue: SubjectViewModel(
            getSubjectsUseCase: container.getSubjectsUseCase,
            createSubjectUseCase: container.createSubjectUseCase,
            authRepository: container.authRepository
        ))
    }

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.subjects.isEmpty {
                DSLoadingView(message: "Loading subjects...")
            } else if viewModel.subjects.isEmpty {
                emptyState
            } else {
                subjectList
            }
        }
        .navigationTitle("My Subjects")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    router.present(.createSubject)
                } label: {
                    Image(systemName: "plus").fontWeight(.semibold)
                }
            }
        }
        .alert("Error", isPresented: $viewModel.showError, presenting: viewModel.error) { _ in
            Button("OK", role: .cancel) {}
        } message: { e in
            Text(e.errorDescription ?? "")
        }
        .task { await viewModel.loadSubjects() }
    }

    private var subjectList: some View {
        List {
            ForEach(viewModel.subjects) { subject in
                Button {
                    router.push(.subjectDetail(subject))
                } label: {
                    SubjectRowView(subject: subject)
                }
                .buttonStyle(.plain)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            }
        }
        .listStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: DSSpacing.lg) {
            Image(systemName: "books.vertical")
                .font(.system(size: 56))
                .foregroundStyle(DSColors.textSecondary.opacity(0.5))
            Text("No subjects yet")
                .font(DSTypography.title3)
            Text("Create your first subject to start organizing your study material.")
                .font(DSTypography.body)
                .foregroundStyle(DSColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DSSpacing.xl)
            DSButton(title: "Create Subject", style: .primary) {
                router.present(.createSubject)
            }
            .padding(.horizontal, DSSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
