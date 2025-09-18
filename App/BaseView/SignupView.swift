//
//  SignupView.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/04.
//

import SwiftUI
import Tools

struct SignupView: View {
    var body: some View {
        Text("Signup")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)
            .environment(\.colorScheme, .light)
    }
}

#Preview {
    SignupView()
}
