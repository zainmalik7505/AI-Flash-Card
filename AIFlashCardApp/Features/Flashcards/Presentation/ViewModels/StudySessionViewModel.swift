//
//  StudySessionViewModel.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 09/06/2026.
//

import Foundation

// WHY a separate ViewModel for study sessions?
// Study mode has completely different state to list mode:
// current card index, flip state, session timing, confidence tracking.
// Mixing them into FlashcardViewModel would make both bloated.

import Foundation

@Observable
final class StudySessionViewModel {

    enum SessionState {
        case studying
        case completed
    }

    var sessionState: SessionState = .studying
    var currentIndex: Int = 0
    var isFlipped: Bool = false
    var sessionCards: [Flashcard] = []
    var results: [(card: Flashcard, confidence: ConfidenceLevel)] = []
    private var sessionStart = Date()

    private let saveUseCase: SaveFlashcardsUseCase
    private let authRepository: any AuthRepository
    private let flashcardRepository: any FlashcardRepository

    init(
        cards: [Flashcard],
        saveUseCase: SaveFlashcardsUseCase,
        authRepository: any AuthRepository,
        flashcardRepository: any FlashcardRepository
    ) {
        self.sessionCards = cards
        self.saveUseCase = saveUseCase
        self.authRepository = authRepository
        self.flashcardRepository = flashcardRepository
    }

    var currentCard: Flashcard? {
        guard currentIndex < sessionCards.count else { return nil }
        return sessionCards[currentIndex]
    }

    var progress: Double {
        guard !sessionCards.isEmpty else { return 0 }
        return Double(currentIndex) / Double(sessionCards.count)
    }

    var remainingCount: Int { sessionCards.count - currentIndex }

    var correctCount: Int {
        results.filter { $0.confidence == .easy || $0.confidence == .medium }.count
    }

    var sessionDuration: TimeInterval {
        Date().timeIntervalSince(sessionStart)
    }

    // No withAnimation here — just pure state mutation
    func flip() {
        isFlipped.toggle()
    }

    func rate(_ confidence: ConfidenceLevel) async {
        guard let card = currentCard else { return }

        results.append((card: card, confidence: confidence))

        do {
            _ = try await saveUseCase.executeReview(card, confidence: confidence)
        } catch {
            // non-fatal
        }

        if currentIndex + 1 >= sessionCards.count {
            sessionState = .completed
            Task { await saveSession() }
        } else {
            currentIndex += 1
            isFlipped = false
        }
    }

    private func saveSession() async {
        guard let userId = authRepository.currentUser()?.id,
              let firstCard = sessionCards.first else { return }

        let session = StudySession(
            id: UUID().uuidString,
            userId: userId,
            subjectId: firstCard.subjectId,
            cardsReviewed: results.count,
            correctCount: correctCount,
            duration: sessionDuration,
            startedAt: sessionStart,
            endedAt: Date()
        )

        try? await flashcardRepository.saveStudySession(session)
    }
}
