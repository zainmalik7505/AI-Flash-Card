//
//  SubjectDetailViewModel.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//


import Foundation

@Observable
final class SubjectDetailViewModel {

    var chapters: [Chapter] = []
    var isLoading = false
    var error: AppError?
    var showError = false
    var showCreateChapter = false
    var newChapterTitle = ""
    var isCreating = false

    private let subject: Subject
    private let subjectRepository: any SubjectRepository

    init(subject: Subject, subjectRepository: any SubjectRepository) {
        self.subject = subject
        self.subjectRepository = subjectRepository
        self.chapters = subject.chapters
    }

    var isCreateFormValid: Bool {
        !newChapterTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func loadChapters() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let subjects = try await subjectRepository.getSubjects(for: subject.id)
            chapters = subjects.first(where: { $0.id == subject.id })?.chapters ?? []
        } catch let e as AppError {
            error = e; showError = true
        } catch {
            self.error = .unknown(error.localizedDescription); showError = true
        }
    }

    func createChapter() async {
        guard isCreateFormValid else { return }
        isCreating = true
        defer { isCreating = false }

        let chapter = Chapter(
            id: UUID().uuidString,
            subjectId: subject.id,
            title: newChapterTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            orderIndex: chapters.count,
            flashcardCount: 0,
            createdAt: Date(),
            updatedAt: Date()
        )

        do {
            let created = try await subjectRepository.createChapter(chapter, in: subject.id)
            chapters.append(created)
            newChapterTitle = ""
            showCreateChapter = false
        } catch let e as AppError {
            error = e; showError = true
        } catch {
            self.error = .unknown(error.localizedDescription); showError = true
        }
    }

    func deleteChapter(at indexSet: IndexSet) async {
        for index in indexSet {
            let chapter = chapters[index]
            do {
                try await subjectRepository.deleteChapter(id: chapter.id, from: subject.id)
                chapters.remove(at: index)
            } catch let e as AppError {
                error = e; showError = true
            } catch {
                self.error = .unknown(error.localizedDescription); showError = true
            }
        }
    }
}
