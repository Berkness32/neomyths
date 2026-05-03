//
//  ContentView.swift
//  NewMyths
//
//  Created by Aaron Berkness on 8/11/24.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    
    @StateObject var viewModel = MainViewModel()
    
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        
        if viewModel.isSignedIn, !viewModel.currentUserId.isEmpty {
            // signed in
            RootView(userId: viewModel.currentUserId)
            
        } else {
            // Make them log in if they haven't yet
            LoginView()
        }

        
        
    } 
}


#Preview {

    return ContentView()
    
}
