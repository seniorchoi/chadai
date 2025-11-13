//
//  ContentView.swift
//  chadaiFrontend
//
//  Created by Seungho Choi on 11/13/25.
//  Root view with navigation for Chad AI app.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            HomeView()
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
