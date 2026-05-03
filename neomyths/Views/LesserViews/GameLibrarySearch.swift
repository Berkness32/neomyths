//
//  GameLibrarySearch.swift
//  NewMyths
//
//  Created by Aaron Berkness on 5/13/25.
//

//
//  GameSearch.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/16/24.
//

import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct GameLibrarySearch: View {
    @State private var inputText: String = ""
    @StateObject var viewModel = GameSearchViewModel()
    
    @State private var prompt: String = "Search for a game..."
    var choices: [String] = ["Games", "Users"]
    @State var setting: String = "Games"
    @State private var errorMessage: String = "Update Successful"
    @State private var showAlert = false

    @State private var debounceWorkItem: DispatchWorkItem?
    @Environment(\.dismiss) private var dismiss

    private let userId: String
    private let choice: String
    

    init(userId: String, choice: String) {
        self.userId = userId
        self.choice = choice
    }

    var body: some View {
        
            
            VStack {
                
                HStack {
                    TextField(prompt, text: $inputText)
                        .padding()
                        .foregroundStyle(Color.darkText)
                        .autocorrectionDisabled()
                        .onChange(of: inputText, initial: false) {
//                            if setting == "Games" {
                            // Cancel any existing work item
                            debounceWorkItem?.cancel()
                            
                            // Create a new work item with a delay
                            debounceWorkItem = DispatchWorkItem {
                                viewModel.searchGame(name: inputText)
                            }
                            
                            // Execute the work item after a delay
                            if let workItem = debounceWorkItem {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
                            }
                            
                        }
                    
                    Button(action: {
                        inputText = ""
                    }) {
                        Image(systemName: "xmark")
                    }
                    .padding(.trailing, 15)
                    
                }
                .padding(.bottom, 10)
                

                Divider()
                    .frame(width: 375)
                    .background(Color.darkText)
                

                ScrollView {
                    ForEach(Array(viewModel.gameIDs.enumerated()), id: \.element) { index, id in
                        Button {
                            save(
                                choice: choice,  // e.g. "next", "playing", etc.
                                gameId: String(id),
                                title: viewModel.gameNames[index],
                                imageUrl: viewModel.gameImages[index],
                                releaseDate: String(viewModel.gameReleaseDates[index]),
                                errorMessage: $errorMessage
                            )
                            showAlert.toggle()
                        } label: {
                            HStack {
                                SearchLesser(
                                    game: id,
                                    gameName: viewModel.gameNames[index],
                                    gameCover: viewModel.gameImages[index],
                                    gameReleaseDate: viewModel.gameReleaseDates[index]
                                )
                                .padding(.leading, 10)
                                Spacer()
                            }
                            .padding(.vertical, 5)
                        }
                        
                        Divider()
                            .frame(width: 350)
                    }
                }
                
                Spacer()
            }
            .foregroundStyle(Color.darkText)
            .background(Color.darkBackground)
            .overlay(
                showAlert ? confirmationAlert : nil
            )
    }
    
    var confirmationAlert: some View {
        VStack(spacing: 20) {
            
            HStack {
                Spacer()
                
                Button(action: {
                    showAlert = false // Close the modal
                }) {
                    Image(systemName: "xmark.circle")
                        .foregroundStyle(Color.black)
                }
            }

            Text(errorMessage)
                .font(.headline)
                .foregroundColor(.black)
                .padding()
        
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(radius: 10)
        .frame(maxWidth: 300)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.black.opacity(0.2), lineWidth: 1)
        )
    }
}

func save(choice: String, gameId: String, title: String, imageUrl: String, releaseDate: String, errorMessage: Binding<String>) {
    print("Attempting to save")
    
    func setMessage(_ text: String) {
        DispatchQueue.main.async { errorMessage.wrappedValue = text }
    }

    // 2️⃣  Check authentication
    guard let uId = Auth.auth().currentUser?.uid else {
        setMessage("You must be logged in to save a game.")
        return
    }
    // Create model
    let game = LibraryGames(id: gameId, title: title, imageUrl: imageUrl, gameReleaseDate: releaseDate)
    
    // Save model
    let db = Firestore.firestore()
    
    db.collection("users")
        .document(uId)
        .collection(choice)
        .document(gameId) // Might want this to be game name
        .setData(game.asDictionary()) { error in
            if let error {
                setMessage("Couldn’t save the game: \(error.localizedDescription)")
            } else {
                setMessage("Game saved successfully!")
            }
        }
}

#Preview {
    GameLibrarySearch(userId: "preview-user-id", choice: "Reviewed")

}
