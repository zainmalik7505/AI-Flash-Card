////
////  FlashcardViewModelTests.swift
////  AIFlashCardApp
////
////  Created by Muhammad Zain on 08/06/2026.
////
//
//
//final class FlashcardViewModelTests: XCTestCase {
//
//    func test_loadFlashcards_populatesArray() async throws {
//        // Arrange — mock repository, no Firebase needed
//        let mockRepo = MockFlashcardRepository(stubbedCards: [
//            Flashcard(id: "1", subjectId: "s1", chapterId: "c1",
//                      front: "Q", back: "A", confidenceLevel: .unseen,
//                      reviewCount: 0, lastReviewedAt: nil, nextReviewAt: nil,
//                      createdAt: Date(), updatedAt: Date())
//        ])
//        let getUseCase = GetFlashcardsUseCase(flashcardRepository: mockRepo)
//        let generateUseCase = GenerateFlashcardsUseCase(
//            aiRepository: MockAIRepository(),
//            flashcardRepository: mockRepo
//        )
//        let vm = FlashcardViewModel(
//            generateFlashcardsUseCase: generateUseCase,
//            getFlashcardsUseCase: getUseCase
//        )
//
//        // Act
//        await vm.loadFlashcards(chapterId: "c1")
//
//        // Assert
//        XCTAssertEqual(vm.flashcards.count, 1)
//        XCTAssertNil(vm.error)
//    }
//}
