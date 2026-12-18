//
//  SubjectRepository.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

protocol SubjectRepository: Sendable {
    func getSubjects(for userId: String) async throws -> [Subject]
    func createSubject(_ subject: Subject) async throws -> Subject
    func updateSubject(_ subject: Subject) async throws -> Subject
    func deleteSubject(id: String) async throws
    func createChapter(_ chapter: Chapter, in subjectId: String) async throws -> Chapter
    func deleteChapter(id: String, from subjectId: String) async throws
}
