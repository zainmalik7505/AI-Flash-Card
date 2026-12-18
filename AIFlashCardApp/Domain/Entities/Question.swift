//
//  Question.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

struct Question: Identifiable, Equatable, Sendable, Codable {
    let id: String
    var text: String
    var options: [String]         // multiple choice options
    var correctAnswer: String
    var explanation: String?      // AI-generated explanation shown after answer
}
