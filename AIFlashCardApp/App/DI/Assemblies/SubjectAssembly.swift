//
//  SubjectAssembly.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

class SubjectAssembly {
    
    private let persistence: PersistenceController
    
    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
    }


    private lazy var _subjectRepository: any SubjectRepository = {
        SwiftDataSubjectRepository()
    }() 

    func makeSubjectRepository() -> any SubjectRepository {
        _subjectRepository
    }

    func makeCreateSubjectUseCase(subjectRepository: any SubjectRepository) -> CreateSubjectUseCase {
        CreateSubjectUseCase(subjectRepository: subjectRepository)
    }

    func makeGetSubjectsUseCase(subjectRepository: any SubjectRepository) -> GetSubjectsUseCase {
        GetSubjectsUseCase(subjectRepository: subjectRepository)
    }
}
