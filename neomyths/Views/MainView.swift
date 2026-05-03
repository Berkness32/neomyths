//
//  MainView.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/29/24.
//

import SwiftUI
import SwiftData
import FirebaseFirestore

struct MainView: View {
    
    private let userId: String
    @StateObject private var viewModel = MainViewModel()

    init(userId: String) {
        self.userId = userId
    }

    var body: some View {
        
        VStack {
            
            TabView { //--------
                HomePage(userId: userId)
                    .tabItem {
                        Label("", systemImage: "house")
                    }
                
                GameSearch(userId: userId)
                    .tabItem {
                        Label("", systemImage: "magnifyingglass")
                    }
                    
                
                newPost(userId: userId)
                    .tabItem {
                        Label("", systemImage: "plus")
                    }
                
                GameLibraryView(userId: userId)
                    .tabItem {
                        Label("", systemImage: "books.vertical")
                    }
                
                ProfileView(userId: userId, tabIndex: 4)
                    .tabItem {
                        Label("", systemImage: "person")
                    }
            }
            .foregroundStyle(.black)
            .background(Color.darkBackground)
            
        }
            
            
    }
}

#Preview {

    return MainView(userId: "preview-user-id")
    
}
