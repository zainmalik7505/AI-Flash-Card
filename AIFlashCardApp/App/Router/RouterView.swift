//
//  RouterView.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 10/06/2026.
//

import SwiftUI

struct RouterView: View {
    @Bindable var router: AppRouter   
    private let container: AppContainer

    init(router: AppRouter, container: AppContainer) {
        self.router = router
        self.container = container
    }

    var body: some View {
        SubjectListView(router: router, container: container)
            .navigationDestination(for: AppRoute.self) { route in
                destinationView(for: route)
            }
            .sheet(item: $router.activeSheet) { sheet in
                sheetView(for: sheet)
            }
            .fullScreenCover(item: $router.activeFullScreen) { screen in
                fullScreenView(for: screen)
            }
    }

    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .subjectDetail(let subject):
            SubjectDetailView(subject: subject, router: router, container: container)
        case .chapterDetail(let chapter, let subject):
            ChapterDetailView(chapter: chapter, subject: subject, router: router, container: container)
        }
    }

    @ViewBuilder
    private func sheetView(for sheet: AppSheet) -> some View {
        switch sheet {
        case .createSubject:
            CreateSubjectSheet(router: router, container: container)
        case .createChapter(let subject):
            CreateChapterSheet(router: router, subject: subject, container: container)
        case .generateFlashcards(let subject, let chapter, let prefillText):
            GenerateFlashcardsSheet(
                router: router,
                subject: subject,
                chapter: chapter,
                prefillText: prefillText,
                container: container
            )
        case .ocr:
            OCRView(router: router, container: container)
        }
    }

    @ViewBuilder
    private func fullScreenView(for screen: AppFullScreen) -> some View {
        switch screen {
        case .studySession(let cards):
            StudySessionView(cards: cards, router: router, container: container)
        case .quiz(let cards):
            QuizView(flashcards: cards, router: router, container: container)
        }
    }
}
