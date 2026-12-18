//
//  SubjectViewModel.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import Foundation

@Observable
final class SubjectViewModel {

    // MARK: - State
    var subjects: [Subject] = []
    var isLoading = false
    var error: AppError?
    var showError = false

    // Sheet state
    var showCreateSubject = false
    var newSubjectName = ""
    var newSubjectColor = "#4F46E5"
    var newSubjectIcon = "book.fill"
    var isCreating = false

    // MARK: - Dependencies
    private let getSubjectsUseCase: GetSubjectsUseCase
    private let createSubjectUseCase: CreateSubjectUseCase
    private let authRepository: any AuthRepository

    init(
        getSubjectsUseCase: GetSubjectsUseCase,
        createSubjectUseCase: CreateSubjectUseCase,
        authRepository: any AuthRepository
    ) {
        self.getSubjectsUseCase = getSubjectsUseCase
        self.createSubjectUseCase = createSubjectUseCase
        self.authRepository = authRepository
    }

    var isCreateFormValid: Bool {
        !newSubjectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Actions
    func loadSubjects() async {
        guard let userId = authRepository.currentUser()?.id else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            subjects = try await getSubjectsUseCase.execute(userId: userId)
        } catch let e as AppError {
            error = e; showError = true
        } catch {
            self.error = .unknown(error.localizedDescription); showError = true
        }
    }

    func createSubject() async {
        guard isCreateFormValid else { return }
        isCreating = true
        defer { isCreating = false }

        do {
            let subject = try await createSubjectUseCase.execute(
                name: newSubjectName,
                colorHex: newSubjectColor,
                iconName: newSubjectIcon
            )
            subjects.append(subject)
            subjects.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            resetCreateForm()
            showCreateSubject = false
        } catch let e as AppError {
            error = e; showError = true
        } catch {
            self.error = .unknown(error.localizedDescription); showError = true
        }
    }

    func resetCreateForm() {
        newSubjectName = ""
        newSubjectColor = "#4F46E5"
        newSubjectIcon = "book.fill"
    }
}
