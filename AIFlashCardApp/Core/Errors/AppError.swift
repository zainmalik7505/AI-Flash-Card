//
//  AppError.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

// WHY a single AppError enum?
// Without this, every layer invents its own error type and you end
// up with FirebaseError, NetworkError, OCRError all being caught
// separately in ViewModels. One type means one switch statement
// in the UI to handle all failure cases uniformly.

enum AppError: LocalizedError, Equatable {

    // MARK: - Network
    case networkUnavailable
    case requestFailed(statusCode: Int)
    case decodingFailed(String)
    case timeout

    // MARK: - Authentication
    case notAuthenticated
    case invalidCredentials
    case emailAlreadyInUse
    case weakPassword

    // MARK: - AI
    case aiProviderUnavailable
    case aiResponseInvalid
    case promptTooLong
    case rateLimitExceeded

    // MARK: - OCR
    case imageProcessingFailed
    case noTextFound

    // MARK: - Persistence
    case saveFailed(String)
    case fetchFailed(String)
    case notFound

    // MARK: - Sync
    case syncFailed(String)
    case conflictDetected

    // MARK: - General
    case unknown(String)

    // WHY errorDescription?
    // LocalizedError lets SwiftUI show `.errorAlert` natively.
    // Every case maps to a user-facing string here so ViewModels
    // never construct error strings themselves.
    var errorDescription: String? {
        switch self {
        case .networkUnavailable:       return "No internet connection. Please check your network."
        case .requestFailed(let code):  return "Request failed (error \(code)). Please try again."
        case .decodingFailed(let msg):  return "Data error: \(msg)"
        case .timeout:                  return "The request timed out. Please try again."
        case .notAuthenticated:         return "You are not signed in."
        case .invalidCredentials:       return "Incorrect email or password."
        case .emailAlreadyInUse:        return "An account with this email already exists."
        case .weakPassword:             return "Password must be at least 8 characters."
        case .aiProviderUnavailable:    return "AI service is currently unavailable."
        case .aiResponseInvalid:        return "AI returned an unexpected response."
        case .promptTooLong:            return "Your notes are too long. Please shorten them."
        case .rateLimitExceeded:        return "Too many requests. Please wait a moment."
        case .imageProcessingFailed:    return "Could not process the image."
        case .noTextFound:              return "No text was detected in the image."
        case .saveFailed(let msg):      return "Could not save data: \(msg)"
        case .fetchFailed(let msg):     return "Could not load data: \(msg)"
        case .notFound:                 return "The requested item was not found."
        case .syncFailed(let msg):      return "Sync failed: \(msg)"
        case .conflictDetected:         return "A sync conflict was detected. Local version kept."
        case .unknown(let msg):         return "Something went wrong: \(msg)"
        }
    }

    // WHY isRetryable?
    // ViewModels use this to decide whether to show a "Try Again"
    // button. The ViewModel doesn't need to know which errors are
    // retryable — that's a domain concern that lives here.
    var isRetryable: Bool {
        switch self {
        case .networkUnavailable, .timeout, .requestFailed, .rateLimitExceeded, .syncFailed:
            return true
        default:
            return false
        }
    }
}
