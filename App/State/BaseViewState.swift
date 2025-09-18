//
//  BaseViewState.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/04.
//

import Domain
import Foundation

@MainActor
public enum BaseViewState {
    case splash
    case feature
    case signup

    case forcedUpdates
    case maintenance(DomainError)
    case networkError(DomainError)
}
