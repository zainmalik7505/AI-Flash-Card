//
//  AppRouter.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 10/06/2026.
//

//App/Router/AppRouter

import SwiftUI

@Observable
final class AppRouter {
    var path = NavigationPath()
    var activeSheet: AppSheet?
    var activeFullScreen: AppFullScreen?

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeLast(path.count)
    }

    func present(_ sheet: AppSheet) {
        activeSheet = sheet
    }

    func presentFullScreen(_ screen: AppFullScreen) {
        activeFullScreen = screen
    }

    func dismiss() {
        activeSheet = nil
        activeFullScreen = nil
    }
}

// MARK: - Routes (push navigation)

enum AppRoute: Hashable {
    case subjectDetail(Subject)
    case chapterDetail(Chapter, Subject)
}

// MARK: - Sheets (modal presentation)

enum AppSheet: Identifiable {
    case createSubject
    case createChapter(Subject)
    case generateFlashcards(Subject, Chapter, prefillText: String)
    case ocr

    var id: String {
        switch self {
        case .createSubject:        return "createSubject"
        case .createChapter:        return "createChapter"
        case .generateFlashcards:   return "generateFlashcards"
        case .ocr:                  return "ocr"
        }
    }
}

// MARK: - Full screen covers

enum AppFullScreen: Identifiable {
    case studySession([Flashcard])
    case quiz([Flashcard])

    var id: String {
        switch self {
        case .studySession: return "studySession"
        case .quiz:         return "quiz"
        }
    }
}
