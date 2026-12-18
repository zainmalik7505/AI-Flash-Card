//
//  AIRepositoryImpl.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

// WHY does AIRepositoryImpl exist separately from GeminiProvider?
//
// GeminiProvider answers: "how do I talk to Gemini's API?"
// AIRepositoryImpl answers: "what do I say to get good flashcards?"
//
// Prompt engineering is a business concern — it affects output quality.
// HTTP mechanics are an infrastructure concern — they affect reliability.
// Mixing them makes both harder to test and iterate on.
//
// To improve flashcard quality: edit AIRepositoryImpl.
// To swap Gemini for Claude: swap GeminiProvider, keep AIRepositoryImpl.

final class AIRepositoryImpl: AIRepository {

    private let provider: any AIProvider
    private let decoder = JSONDecoder()

    init(provider: any AIProvider) {
        self.provider = provider
    }

    // MARK: - Generate Flashcards

    func generateFlashcards(
        from text: String,
        subject: String,
        count: Int
    ) async throws -> [Flashcard] {

        let prompt = buildFlashcardPrompt(text: text, subject: subject, count: count)
        let system = flashcardSystemInstruction

        let rawJSON = try await provider.generate(prompt: prompt, systemInstruction: system)

        // Parse Gemini's JSON response into DTOs
        guard let data = rawJSON.data(using: .utf8) else {
            throw AppError.aiResponseInvalid
        }

        let dto: FlashcardGenerationDTO
        do {
            dto = try decoder.decode(FlashcardGenerationDTO.self, from: data)
        } catch {
            throw AppError.decodingFailed("Flashcard JSON parsing failed: \(error.localizedDescription)")
        }

        guard !dto.flashcards.isEmpty else {
            throw AppError.aiResponseInvalid
        }

        // Map DTOs → Domain entities
        // WHY generate IDs here?
        // The AI doesn't know your ID scheme. The Infrastructure
        // layer assigns IDs before handing to the domain.
        return dto.flashcards.map { item in
            Flashcard(
                id: UUID().uuidString,
                subjectId: "",        // caller (Use Case) fills these in
                chapterId: "",
                front: item.front,
                back: item.back,
                confidenceLevel: .unseen,
                reviewCount: 0,
                lastReviewedAt: nil,
                nextReviewAt: nil,
                createdAt: Date(),
                updatedAt: Date()
            )
        }
    }

    // MARK: - Generate Quiz

    func generateQuiz(
        from flashcards: [Flashcard],
        questionCount: Int
    ) async throws -> Quiz {

        let prompt = buildQuizPrompt(flashcards: flashcards, count: questionCount)
        let system = quizSystemInstruction

        let rawJSON = try await provider.generate(prompt: prompt, systemInstruction: system)

        guard let data = rawJSON.data(using: .utf8) else {
            throw AppError.aiResponseInvalid
        }

        let dto: QuizGenerationDTO
        do {
            dto = try decoder.decode(QuizGenerationDTO.self, from: data)
        } catch {
            throw AppError.decodingFailed("Quiz JSON parsing failed: \(error.localizedDescription)")
        }

        let questions = dto.questions.map { q in
            Question(
                id: UUID().uuidString,
                text: q.text,
                options: q.options,
                correctAnswer: q.correctAnswer,
                explanation: q.explanation
            )
        }

        let subjectId = flashcards.first?.subjectId ?? ""
        let chapterId = flashcards.first?.chapterId

        return Quiz(
            id: UUID().uuidString,
            subjectId: subjectId,
            chapterId: chapterId,
            title: dto.title,
            questions: questions,
            attempts: [],
            createdAt: Date()
        )
    }

    // MARK: - Improve Flashcard

    func improveFlashcard(_ flashcard: Flashcard) async throws -> Flashcard {
        let prompt = """
        Improve this flashcard to be clearer and more memorable.
        
        Current front: \(flashcard.front)
        Current back: \(flashcard.back)
        
        Return JSON: {"front": "improved question", "back": "improved answer"}
        """

        let rawJSON = try await provider.generate(
            prompt: prompt,
            systemInstruction: "You are an expert educator. Improve flashcards to be concise and memorable."
        )

        guard let data = rawJSON.data(using: .utf8),
              let dto = try? decoder.decode(FlashcardGenerationDTO.FlashcardDTO.self, from: data) else {
            throw AppError.aiResponseInvalid
        }

        var improved = flashcard
        improved.front = dto.front
        improved.back = dto.back
        improved.updatedAt = Date()
        return improved
    }

    // MARK: - Prompts
    // WHY keep prompts here and not in the provider?
    // Prompts are business logic — they define WHAT we ask for.
    // The provider only knows HOW to send a request.
    // This also makes prompt A/B testing easy: swap prompt strings
    // without touching any networking code.

    private var flashcardSystemInstruction: String {
        """
        You are an expert educator and study material creator.
        Your task is to create high-quality flashcards from study notes.
        
        Rules:
        - Each flashcard front must be a clear, specific question or term
        - Each flashcard back must be a concise, accurate answer or definition
        - Never copy text verbatim — rephrase for better retention
        - Focus on key concepts, definitions, and relationships
        - Vary question types: definitions, applications, comparisons
        
        You MUST respond with valid JSON only. No markdown, no explanation.
        """
    }

    private func buildFlashcardPrompt(text: String, subject: String, count: Int) -> String {
        """
        Subject: \(subject)
        
        Study notes:
        \(text)
        
        Create exactly \(count) flashcards from these notes.
        
        Respond with this exact JSON structure:
        {
          "flashcards": [
            {
              "front": "question or term here",
              "back": "answer or definition here"
            }
          ]
        }
        """
    }

    private var quizSystemInstruction: String {
        """
        You are an expert educator creating multiple-choice quiz questions.
        
        Rules:
        - Each question must have exactly 4 options
        - Only one option must be correct
        - Wrong options must be plausible but clearly incorrect
        - Include a brief explanation for the correct answer
        - Questions should test understanding, not just memorization
        
        You MUST respond with valid JSON only. No markdown, no explanation.
        """
    }

    private func buildQuizPrompt(flashcards: [Flashcard], count: Int) -> String {
        let cardSummary = flashcards.prefix(20).map {
            "Q: \($0.front)\nA: \($0.back)"
        }.joined(separator: "\n\n")

        return """
        Create a \(count)-question multiple choice quiz based on these flashcards:
        
        \(cardSummary)
        
        Respond with this exact JSON structure:
        {
          "title": "Quiz title here",
          "questions": [
            {
              "text": "question text",
              "options": ["option A", "option B", "option C", "option D"],
              "correctAnswer": "option A",
              "explanation": "why this is correct"
            }
          ]
        }
        """
    }
}
