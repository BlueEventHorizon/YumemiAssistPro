//
//  NetworkErrorView.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/04.
//

import Domain
import SwiftUI
import Tools

struct NetworkErrorView: View {
    init(domainError: DomainError) {}

    var body: some View {
        Text("Network Error")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)
            .environment(\.colorScheme, .light)
    }
}

#Preview {
    NetworkErrorView(domainError: .networkError(.response(501)))
}
