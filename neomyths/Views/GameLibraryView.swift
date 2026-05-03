//
//  GameLibraryView.swift
//  NewMyths
//
//  Created by Aaron Berkness on 8/19/24.
//

import SwiftUI
import FirebaseFirestore

struct GameLibraryView: View {
    @StateObject var viewModel = GameLibraryViewModel()
    @FirestoreQuery var currentGames: [LibraryGames]
    @FirestoreQuery var reviewedGames: [LibraryGames]
    @FirestoreQuery var nextGames: [LibraryGames]
    
    var choices: [String] = ["Reviewed", "Current", "Next"]
    @State var setting: String = "Current"
    
    @Environment(\.dismiss) private var dismiss
    @State private var isShowingSearch = false
    
    private let userId: String
    
    init(userId: String) {
        self.userId = userId
        self._currentGames = FirestoreQuery(
            collectionPath: "users/\(userId)/current")
        self._reviewedGames = FirestoreQuery(
            collectionPath: "users/\(userId)/reviewed")
        self._nextGames = FirestoreQuery(
            collectionPath: "users/\(userId)/next")
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                Picker("Setting", selection: $setting) {
                    ForEach(choices, id: \.self) { choice in
                        Text(choice)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 350)
                .padding()
                
                Divider()
                    .background(Color.darkText)
                
                List {
                    
                    if setting == "Current" {
                        
                        ForEach(currentGames) { game in
                            NavigationLink(destination: GamePage(
                                tabIndex: 3,
                                Id: Int(game.id) ?? 0,
                                gameName: game.title,
                                gameCover: game.imageUrl, userId: userId, releaseDate: game.releaseEpoch).navigationBarBackButtonHidden(true)) {
                                    GameLibraryLesser(game: Int(game.id) ?? 0, gameName: game.title, gameCover: game.imageUrl, gameReleaseDate: game.gameReleaseDate)
                                        .swipeActions(edge: .trailing) {
                                            Button("Delete") {
                                                viewModel.delete(id: game.id, library: "current")
                                            }
                                            .tint(Color.red)
                                        }
                                        .padding(.vertical, 5)
                                }
                        }
                        
                        Button (action: {
                            isShowingSearch = true
                        }) {
                            HStack {
                                Spacer()
                                Image(systemName: "plus")
                                Spacer()
                            }
                            .foregroundStyle(.primary)
                        }
                        
                        
                    } else if setting == "Reviewed" {
                        ForEach(reviewedGames) { game in
                            NavigationLink(destination: GamePage(
                                tabIndex: 3,
                                Id: Int(game.id) ?? 0,
                                gameName: game.title,
                                gameCover: game.imageUrl, userId: userId, releaseDate: game.releaseEpoch).navigationBarBackButtonHidden(true)) {
                                    GameLibraryLesser(game: Int(game.id) ?? 0, gameName: game.title, gameCover: game.imageUrl, gameReleaseDate: game.gameReleaseDate)
                                        .padding(.vertical, 5)
                                }
                        }
                        
                    } else if setting == "Next" {
                        ForEach(nextGames) { game in
                            NavigationLink(destination: GamePage(
                                tabIndex: 3,
                                Id: Int(game.id) ?? 0,
                                gameName: game.title,
                                gameCover: game.imageUrl,
                                userId: userId, releaseDate: game.releaseEpoch).navigationBarBackButtonHidden(true)) {
                                    // Add release date and maybe studio
                                    GameLibraryLesser(game: Int(game.id) ?? 0, gameName: game.title, gameCover: game.imageUrl, gameReleaseDate: game.gameReleaseDate)
                                        .swipeActions(edge: .trailing) {
                                            Button("Delete") {
                                                viewModel.delete(id: game.id, library: "next")
                                            }
                                            .tint(Color.red)
                                        }
                                        .padding(.vertical, 5)
                                }
                        }
                        
                        Button (action: {
                            isShowingSearch = true
                        }) {
                            HStack {
                                Spacer()
                                Image(systemName: "plus")
                                Spacer()
                            }
                            .foregroundStyle(.primary)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)    // <- ✨ removes the UIKit background
                .listRowBackground(Color.darkText)
                .background(Color.darkBackground)    // now your color shows through
                .listRowSpacing(15)
            }
            .background(Color.darkBackground)
            
        }
        .background(Color.darkBackground)
        .sheet(isPresented: $isShowingSearch) {
            GameLibrarySearch(userId: userId, choice: setting.lowercased())
                .presentationDetents([.large]) // Forces the sheet to go full height
        }
        
    }
    
    
}

#Preview {
    GameLibraryView(userId: "preview-user-id")
        .environmentObject(MainViewModel())  // ← supply your rootViewModel here

}
