//
//  MaintenanceView.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/04.
//

import Domain
import SwiftUI
import Tools

struct MaintenanceView: View {
    init(domainError: DomainError) {}

    var body: some View {
        Text("Maintenance")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)
            .environment(\.colorScheme, .light)
    }
}

#Preview {
    MaintenanceView(domainError: .networkError(.response(501)))
}
