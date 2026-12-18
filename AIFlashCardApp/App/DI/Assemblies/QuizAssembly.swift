//
//  QuizAssembly.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

class QuizAssembly {
    
    private let persistence: PersistenceController
    
    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
    }

    private lazy var _quizRepository: any QuizRepository = {
        SwiftDataQuizRepository()
    }()

    func makeQuizRepository() -> any QuizRepository {
        _quizRepository
    }

    func makeGenerateQuizUseCase(
        aiRepository: any AIRepository,
        quizRepository: any QuizRepository
    ) -> GenerateQuizUseCase {
        GenerateQuizUseCase(aiRepository: aiRepository, quizRepository: quizRepository)
    }
    
    func makeSubmitQuizUseCase(quizRepository: any QuizRepository) -> SubmitQuizUseCase {
        SubmitQuizUseCase(quizRepository: quizRepository)
    }
}
