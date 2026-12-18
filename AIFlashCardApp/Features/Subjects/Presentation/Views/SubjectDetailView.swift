//
//  SubjectDetailView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct SubjectDetailView: View {
    let subject: Subject
    private let container: AppContainer

    @State private var viewModel: SubjectDetailViewModel
    @Environment(AppRouter.self) private var router

    init(subject: Subject, router: AppRouter, container: AppContainer) {
        self.subject = subject
        self.container = container
        _viewModel = State(initialValue: SubjectDetailViewModel(
            subject: subject,
            subjectRepository: container.subjectRepository
        ))
    }

    var body: some View {
        List {
            if viewModel.chapters.isEmpty && !viewModel.isLoading {
                emptyState
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            } else {
                ForEach(viewModel.chapters) { chapter in
                    Button {
                        router.push(.chapterDetail(chapter, subject))
                    } label: {
                        ChapterRowView(chapter: chapter)
                    }
                    .buttonStyle(.plain)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                }
                .onDelete { indexSet in
                    Task { await viewModel.deleteChapter(at: indexSet) }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(subject.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    router.present(.createChapter(subject))
                } label: {
                    Image(systemName: "plus").fontWeight(.semibold)
                }
            }
        }
        .alert("Error", isPresented: $viewModel.showError, presenting: viewModel.error) { _ in
            Button("OK", role: .cancel) {}
        } message: { e in
            Text(e.errorDescription ?? "An error occurred.")
        }
        .task { await viewModel.loadChapters() }
        .overlay {
            if viewModel.isLoading { DSLoadingView() }
        }
    }

    private var emptyState: some View {
        VStack(spacing: DSSpacing.lg) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 48))
                .foregroundStyle(DSColors.textSecondary.opacity(0.4))
            Text("No chapters yet")
                .font(DSTypography.title3)
            Text("Add chapters to organize your flashcards by topic.")
                .font(DSTypography.body)
                .foregroundStyle(DSColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DSSpacing.xl)
            DSButton(title: "Add Chapter", style: .primary) {
                router.present(.createChapter(subject))
            }
            .padding(.horizontal, DSSpacing.xl)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DSSpacing.xxxl)
    }
}
