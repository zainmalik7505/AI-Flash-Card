//
//  Factory.swift
//  AIFlashCardApp
//
//  Created by Muhammad Zain on 08/06/2026.
//

import Foundation

// WHY a generic Factory<T> wrapper?
// It lets you register any dependency as either:
//   - .singleton  → created once, same instance returned every time
//   - .transient  → fresh instance created on every resolve
//
// This distinction matters:
//   Singletons  → NetworkMonitor, SwiftDataManager (expensive to create)
//   Transients  → Use Cases, ViewModels (cheap, stateless, safer for testing)

enum FactoryScope {
    case singleton
    case transient
}

final class Factory<T> {
    private let scope: FactoryScope
    private let builder: () -> T
    private var instance: T?

    init(scope: FactoryScope = .transient, builder: @escaping () -> T) {
        self.scope = scope
        self.builder = builder
    }

    func resolve() -> T {
        switch scope {
        case .singleton:
            if let existing = instance { return existing }
            let created = builder()
            instance = created
            return created

        case .transient:
            return builder()
        }
    }
}
