//
//  CreateSubjectSheet.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import SwiftUI

struct CreateSubjectSheet: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.dismiss) private var dismiss
    private let container: AppContainer

    @State private var viewModel: SubjectViewModel

    init(router: AppRouter, container: AppContainer) {
        self.container = container
        _viewModel = State(initialValue: SubjectViewModel(
            getSubjectsUseCase: container.getSubjectsUseCase,
            createSubjectUseCase: container.createSubjectUseCase,
            authRepository: container.authRepository
        ))
    }

    let iconOptions  = ["book.fill","atom","function","globe.americas.fill",
                        "flask.fill","music.note","paintpalette.fill","cpu.fill"]
    let colorOptions = ["#4F46E5","#0EA5E9","#10B981","#F59E0B",
                        "#EF4444","#8B5CF6","#EC4899","#14B8A6"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Subject Name") {
                    TextField("e.g. Physics, History", text: $viewModel.newSubjectName)
                }
                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                        ForEach(iconOptions, id: \.self) { icon in
                            Button {
                                viewModel.newSubjectIcon = icon
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(viewModel.newSubjectIcon == icon ? DSColors.primaryLight : DSColors.surfaceCard)
                                        .frame(height: 52)
                                    Image(systemName: icon)
                                        .font(.system(size: 22))
                                        .foregroundStyle(viewModel.newSubjectIcon == icon ? DSColors.primary : DSColors.textSecondary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, DSSpacing.xs)
                }
                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 10) {
                        ForEach(colorOptions, id: \.self) { hex in
                            Button {
                                viewModel.newSubjectColor = hex
                            } label: {
                                ZStack {
                                    Circle().fill(Color(hex: hex)).frame(width: 32, height: 32)
                                    if viewModel.newSubjectColor == hex {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, DSSpacing.xs)
                }
            }
            .navigationTitle("New Subject")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        Task {
                            await viewModel.createSubject()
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
