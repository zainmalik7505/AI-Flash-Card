//
//  AppContainer.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

// WHY a central AppContainer?
// All dependency wiring lives here. If you need to change which
// AIProvider is active, you change one line in this file.
// Nothing else in the codebase needs to know.
//
// WHY not use @EnvironmentObject everywhere?
// @EnvironmentObject is a SwiftUI mechanism, not a DI mechanism.
// It ties your dependencies to the view hierarchy, making unit
// testing impossible. The container is plain Swift — any test
// can create it and swap implementations.

@MainActor
final class AppContainer {

    // MARK: - Shared instance
    // WHY one shared instance?
    // The container itself is the one acceptable singleton.
    // It holds everything else. Tests can create their own
    // AppContainer with mock assemblies instead.
    static let shared = AppContainer()

    // MARK: - Assemblies
    // Each assembly registers its own slice of the dependency graph.
    // The container composes them.
    private let authAssembly: AuthenticationAssembly
    private let flashcardAssembly: FlashcardAssembly
    private let quizAssembly: QuizAssembly
    private let ocrAssembly: OCRAssembly
    private let subjectAssembly: SubjectAssembly

    // MARK: - Init
    // WHY accept assemblies as parameters?
    // Tests pass in mock assemblies:
    //   AppContainer(authAssembly: MockAuthAssembly())
    // Production uses the defaults below.
    init(
        authAssembly: AuthenticationAssembly? = nil,
        flashcardAssembly: FlashcardAssembly? = nil,
        quizAssembly: QuizAssembly? = nil,
        ocrAssembly: OCRAssembly? = nil,
        subjectAssembly: SubjectAssembly? = nil
    ) {
        self.authAssembly     = authAssembly     ?? AuthenticationAssembly()
        self.flashcardAssembly = flashcardAssembly ?? FlashcardAssembly()
        self.quizAssembly     = quizAssembly     ?? QuizAssembly()
        self.ocrAssembly      = ocrAssembly      ?? OCRAssembly()
        self.subjectAssembly  = subjectAssembly  ?? SubjectAssembly()
    }

    // MARK: - Repositories (resolved via assemblies)
    // WHY expose repositories on the container?
    // Use Cases need repositories. Assemblies build use cases.
    // Having one resolution point avoids assemblies calling each
    // other, which would create tight coupling between assemblies.

    var authRepository: any AuthRepository {
        authAssembly.makeAuthRepository()
    }

    var flashcardRepository: any FlashcardRepository {
        flashcardAssembly.makeFlashcardRepository()
    }

    var quizRepository: any QuizRepository {
        quizAssembly.makeQuizRepository()
    }

    var aiRepository: any AIRepository {
        flashcardAssembly.makeAIRepository()
    }

    var ocrRepository: any OCRRepository {
        ocrAssembly.makeOCRRepository()
    }

    var subjectRepository: any SubjectRepository {
        subjectAssembly.makeSubjectRepository()
    }

    // MARK: - Use Cases
    var loginUseCase: LoginUseCase {
        authAssembly.makeLoginUseCase(authRepository: authRepository)
    }

    var registerUseCase: RegisterUseCase {
        authAssembly.makeRegisterUseCase(authRepository: authRepository)
    }

    var logoutUseCase: LogoutUseCase {
        authAssembly.makeLogoutUseCase(authRepository: authRepository)
    }

    var generateFlashcardsUseCase: GenerateFlashcardsUseCase {
        flashcardAssembly.makeGenerateFlashcardsUseCase(
            aiRepository: aiRepository,
            flashcardRepository: flashcardRepository
        )
    }

    var getFlashcardsUseCase: GetFlashcardsUseCase {
        flashcardAssembly.makeGetFlashcardsUseCase(
            flashcardRepository: flashcardRepository
        )
    }

    var saveFlashcardsUseCase: SaveFlashcardsUseCase {
        flashcardAssembly.makeSaveFlashcardsUseCase(
            flashcardRepository: flashcardRepository
        )
    }

    var generateQuizUseCase: GenerateQuizUseCase {
        quizAssembly.makeGenerateQuizUseCase(
            aiRepository: aiRepository,
            quizRepository: quizRepository
        )
    }

    var extractTextUseCase: ExtractTextUseCase {
        ocrAssembly.makeExtractTextUseCase(ocrRepository: ocrRepository)
    }

    var createSubjectUseCase: CreateSubjectUseCase {
        subjectAssembly.makeCreateSubjectUseCase(subjectRepository: subjectRepository)
    }

    var getSubjectsUseCase: GetSubjectsUseCase {
        subjectAssembly.makeGetSubjectsUseCase(subjectRepository: subjectRepository)
    }
    
    var submitQuizUseCase: SubmitQuizUseCase {
        quizAssembly.makeSubmitQuizUseCase(quizRepository: quizRepository)
    }
}
