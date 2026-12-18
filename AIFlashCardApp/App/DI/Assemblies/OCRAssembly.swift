//
//  OCRAssembly.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//


import Foundation

class OCRAssembly {

    private lazy var _ocrRepository: any OCRRepository = {
        VisionOCRRepository()
    }() 

    func makeOCRRepository() -> any OCRRepository {
        _ocrRepository
    }

    func makeExtractTextUseCase(ocrRepository: any OCRRepository) -> ExtractTextUseCase {
        ExtractTextUseCase(ocrRepository: ocrRepository)
    }
}
