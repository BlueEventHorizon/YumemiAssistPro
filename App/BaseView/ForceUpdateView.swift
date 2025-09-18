//
//  ForceUpdateView.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/04.
//

import SwiftUI
import Tools

struct ForceUpdateView: View {
    var body: some View {
        Text("Force Update")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)
            .environment(\.colorScheme, .light)
    }
}

#Preview {
    ForceUpdateView()
}
