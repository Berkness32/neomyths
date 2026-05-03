//
//  GameSearch.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/16/24.
//

import SwiftUI

struct GameSearch: View {
    @State private var inputText: String = ""
    @StateObject var viewModel = GameSearchViewModel()
    
    @State private var prompt: String = "Search for a game..."
    var choices: [String] = ["Games", "Users"]
    @State var setting: String = "Games"
    @State private var errorMessage: String = ""
    @FocusState private var isTextFieldFocused: Bool

    @State private var debounceWorkItem: DispatchWorkItem?
    @Environment(\.dismiss) private var dismiss
    
    private let userId: String
    
    init(userId: String) {
        self.userId = userId
    }
    
    var body: some View {
        
        NavigationView {
            
            VStack {
                
                HStack {
                    TextField(prompt, text: $inputText)
                        .padding()
                        .foregroundStyle(Color.darkText)
                        .autocorrectionDisabled()
                        .focused($isTextFieldFocused) // Bind focus state to the TextField
                        .onChange(of: setting, initial: false) {
                            if setting == "Users" {
                                prompt = "Search for a user..."
                                inputText = ""
                            } else {
                                prompt = "Search for a game..."
                                inputText = ""
                            }
                        }
                        .onChange(of: inputText, initial: false) {
                            if setting == "Games" {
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
                            } else if setting == "Users" {
                                // Cancel any existing work item
                                debounceWorkItem?.cancel()
                                
                                // Create a new work item with a delay
                                debounceWorkItem = DispatchWorkItem {
                                    viewModel.searchUsers(inputText: inputText) { result in
                                        switch result {
                                        case .success:
                                            errorMessage = "" // Clear error
                                        case .failure(let error):
                                            errorMessage = error.localizedDescription
                                        }
                                    }
                                }
                                
                                // Execute the work item after a delay
                                if let workItem = debounceWorkItem {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
                                }
                                
                            }
                            
                        }
                    
                    Button(action: {
                        inputText = ""
                    }) {
                        Image(systemName: "xmark")
                    }
                    .padding(.trailing, 15)
                    
                }
                .padding(.bottom, 5)
                
                Picker("Setting", selection: $setting) {
                    ForEach(choices, id: \.self) { choice in
                        Text(choice)
                    }
                }
                .pickerStyle(.segmented)
//                .frame(width: .infinity)
                .padding(.horizontal, 15)
                .padding(.bottom, 10)
                
                Divider()
                    .background(Color.darkText)
                
                if setting == "Games" {
                    ScrollView {
                        ForEach(Array(viewModel.gameIDs.enumerated()), id: \.element) { index, id in
                            NavigationLink(destination: GamePage(tabIndex: 1, Id: id, gameName: viewModel.gameNames[index], gameCover: viewModel.gameImages[index], userId: userId, releaseDate: viewModel.gameReleaseDates[index]).navigationBarBackButtonHidden(true)) {
                                HStack {
                                    SearchLesser(game: id, gameName: viewModel.gameNames[index], gameCover: viewModel.gameImages[index], gameReleaseDate: viewModel.gameReleaseDates[index])
                                        .padding(.leading, 10)
                                    Spacer()
                                }
                                .padding(.vertical, 5)
                            }
                            
                            Divider()
                                .padding(.horizontal, 5)
                        }
                    }
                } else if setting == "Users" {
                    if !viewModel.matchedUsers.isEmpty {
                        ForEach(viewModel.matchedUsers) { user in
                            NavigationLink(destination: ProfileView(userId: user.id, tabIndex: 1).navigationBarBackButtonHidden(true)) {
                                HStack {
                                    Text(user.username)
                                        .padding()
                                    Spacer()
                                }
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(Color.darkText.opacity(0.5))
                                }
                                .padding(.horizontal, 15)
                                .padding(.vertical, 10)
                            }
                        }
                    } else if !errorMessage.isEmpty {
                        Text("Error: \(errorMessage)")
                            .foregroundColor(.red)
                    }
                }
                
                Spacer()
            }
            .foregroundStyle(Color.darkText)
            .background(Color.darkBackground)
            
            .toolbar {
                // Only show the "Done" button when the TextField is focused
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    if isTextFieldFocused {
                        Button("Done") {
                            // Dismiss the keyboard when Done is pressed
                            isTextFieldFocused = false
                        }
                        .foregroundStyle(Color.darkText)
                        
                    }
                }
            }

            
        }
        .foregroundStyle(Color.darkText)
        .background(Color.darkBackground)
        
    }
}

#Preview {
    GameSearch(userId: "preview-user-id")
        .environmentObject(MainViewModel())  // ← supply your rootViewModel here
    
}
