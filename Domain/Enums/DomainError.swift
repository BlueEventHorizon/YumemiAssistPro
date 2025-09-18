//
//  DomainError.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/04.
//

import Foundation

public protocol DomainErrorProtocol: LocalizedError {}

public enum DomainError: DomainErrorProtocol {
    case networkError(NetworkError)
    case systemError(SystemError)
    case apiError(APIError)
    case maintenanceError(String)

    case fatal(LocalizedError?)
    case unknown
}

public enum NetworkError: LocalizedError, Equatable {
    case response(_ statusCode: Int)
}

public enum SystemError: LocalizedError, Equatable {
    case unknown
}

public enum APIError: LocalizedError, Equatable {
    case unknown
}
