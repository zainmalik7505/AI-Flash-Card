//
//  CreateChapterSheet.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import SwiftUI

struct CreateChapterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: SubjectDetailViewModel
    private let container: AppContainer

    init(router: AppRouter, subject: Subject, container: AppContainer) {
        self.container = container
        _viewModel = State(initialValue: SubjectDetailViewModel(
            subject: subject,
            subjectRepository: container.subjectRepository
        ))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Chapter Title") {
                    TextField("e.g. Chapter 1: Introduction", text: $viewModel.newChapterTitle)
                }
            }
            .navigationTitle("New Chapter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        Task {
                            await viewModel.createChapter()
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.isCreateFormValid || viewModel.isCreating)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
