//
//  newPost.swift
//  NewMyths
//
//  Created by Aaron Berkness on 4/30/25.
//

import SwiftUI
import SwiftData
import FirebaseFirestore
import PhotosUI

struct newPost: View {
    @StateObject var viewModel = addUpdateViewModel()
    @FirestoreQuery var games: [LibraryGames]
    
    @State private var pickerItem: PhotosPickerItem?
    @State private var postImage: UIImage? = nil
    @State private var isImageSelected: Bool = false // Track if an image is selected

    @State private var prompt: String = "Quest Name, K/D, or Ranking"
    @State private var showAttribute: Bool = false
    var choices: [String] = ["Update", "Review"]
    @State var setting: String = "Update"
    @State private var selectedGameName: String = "" // Holds the selected game name
    @State private var changeGame: Bool = false // Controls sheet presentation
    
//    @FocusState private var isTextFieldFocused: Bool
    enum Field: Hashable { case attribute, thoughts }
    @FocusState private var focus: Field?
    
    @State private var selectedGame: LibraryGames?
    
    private let userId: String
    @State private var showAlert = false
    
    init(userId: String) {
        self.userId = userId
        self._games = FirestoreQuery(
            collectionPath: "users/\(userId)/current")
        
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                
                // Button to display the title and show picker on tap
                Button(action: {
                    changeGame.toggle()
                }) {
                    if changeGame == false {
                        if selectedGameName == "3232" {
                            
                            Image(systemName: "gamecontroller")
                                .font(.title)
                                .foregroundColor(Color.darkText)
                                .padding()
                                .transition(.opacity)
                            Image(systemName: "chevron.down")
                                .foregroundStyle(Color.darkText)
                            
                        } else {
                            
                            Text(selectedGameName.isEmpty ? (games.first?.title ?? "Select a Game") : selectedGameName)
                                .font(.title)
                                .bold()
                                .foregroundColor(Color.darkText)
                                .padding()
                                .transition(.opacity)
                            Image(systemName: "chevron.down")
                                .foregroundStyle(Color.darkText)
                        }
                        
                    } else {
                        Picker("Game", selection: $selectedGameName) {
                            ForEach(games) { game in
                                Text(game.title).tag(game.title)
                                    .foregroundStyle(Color.darkText)
                            }
                            Image(systemName: "gamecontroller").tag("3232")
                                .foregroundStyle(Color.darkText)
                        }
                        .pickerStyle(.wheel)
                        .transition(.blurReplace())
                        
                    }
                }
                
                
                if changeGame == false {
                    Picker("Setting", selection: $setting) {
                        ForEach(choices, id: \.self) { choice in
                            Text(choice)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 300)
                    .padding(.bottom, 10)
                    .onChange(of: setting, initial: false) {_, newValue in
                        withAnimation(.easeInOut) { // Animate the transition when setting changes
                            showAttribute = (newValue == "Review")
                            viewModel.gameAttribute = ""
                        }
                    }
                                        
                    
                    if !showAttribute {
                        HStack{
                            Button("Add Subtitle") {
                                withAnimation(.easeInOut) {        // animated toggle
                                    showAttribute = true
                                    viewModel.gameAttribute = ""
                                }
                            }
                            .padding()
                            .foregroundStyle(Color.darkText)
                            .opacity(0.5)
                            .transition(.opacity)                  // fade out
                            
                            Spacer()
                        }
                    }

                    // ───────── 2. TextField + “minus” ─────────
                    if showAttribute {
                        HStack(spacing: 8) {
                            // Conditional view based on setting value
                            if setting == "Review" {
                                // Slider for choosing review score
                                HStack {
                                    Text("Review Score: ") // Display the score
                                        .foregroundColor(Color.darkText)
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                        .padding()
                                    
                                    Picker("Review Score", selection: $viewModel.gameAttribute) {
                                        ForEach(0..<11) { score in
                                            Text("\(score)").tag(String(score))
                                                .foregroundStyle(Color.darkText)
                                        }
                                    }
                                    .pickerStyle(WheelPickerStyle()) // Use the wheel-style picker
                                    .frame(height: 100) // Adjust the height to fit the picker style
                                    .clipped() // Ensure the picker doesn't overflow its frame
                                    .onAppear {
                                        if viewModel.gameAttribute.isEmpty {
                                            viewModel.gameAttribute = "5" // Set default value to "5" if it's empty
                                        }
                                    }
                                }
                            } else {
                                // TextField for "Update" setting
                                TextField(
                                    "Quest Name, K/D, or Ranking",
                                    text: $viewModel.gameAttribute
                                )
                                .padding()
                                .foregroundStyle(Color.darkText)
                                .focused($focus, equals: .attribute)
                                .onChange(of: setting) { _, _ in
                                    viewModel.gameAttribute = "" // Reset when the setting changes
                                }

                                Button {
                                    withAnimation(.easeInOut) {
                                        showAttribute = false      // Hide and reset
                                        viewModel.gameAttribute = ""
                                    }
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.title2)
                                        .padding()
                                        .foregroundStyle(Color.darkText)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        // Transition for the content
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                    }

                }
                
                Divider()
                    .frame(width: 375)
                
                if changeGame == false {
                    TextField("Thoughts", text: $viewModel.thoughts, axis: .vertical)
                        .lineLimit(5...5)
                        .padding()
                        .foregroundStyle(Color.darkText)
                        .focused($focus, equals: .thoughts)
                    
                    if !isImageSelected {
                        PhotosPicker(selection: $pickerItem,
                                     matching: .images,
                                     photoLibrary: .shared()) {
                            Label("Add Photo", systemImage: "photo")
                                .foregroundStyle(Color.darkText)
                        }
                         .onChange(of: pickerItem) { _, _ in
                             Task {
                                 if let data = try? await pickerItem?.loadTransferable(type: Data.self),
                                    let uiImg = UIImage(data: data) {
                                     await MainActor.run {
                                         postImage = uiImg
                                         isImageSelected = true
                                     }
                                 }
                             }
                         }
                        .padding(.bottom, 30)
                    } else {
                        
                        if let postImage {
                            ZStack {
                                Image(uiImage: postImage)
                                    .resizable()
                                    .scaledToFit()
                                    .clipShape(RoundedRectangle(cornerRadius: 20))

                                Button {
                                    self.postImage = nil
                                    self.pickerItem = nil
                                    self.isImageSelected = false
                                } label: {
                                    Image(systemName: "xmark")
                                        .foregroundColor(.white)
                                        .font(.system(size: 24))
                                        .padding(8)
                                }
                                .position(x: 360, y: 20)
                            }
                            .frame(height: 200)
                        }

                    }
                }
                
                
                Spacer()
                
                
                if changeGame == false {
  
                    Button(action: {
                        
                        Task { @MainActor in
                            if selectedGameName.isEmpty {
                                print("selectedGameName is empty")
                                selectedGameName = games.first?.title ?? "3232"
                            }
                            print(selectedGameName)
                            viewModel.gameName = selectedGameName
                            viewModel.postType = setting
                            viewModel.postImage = postImage
                            if selectedGameName == "3232" {
                                viewModel.gameId = "-3232"
                                viewModel.gameCoverUrl = "empty"
                            } else {
                                for game in games {
                                    if game.title == selectedGameName {
                                        viewModel.gameId = game.id
                                        viewModel.gameCoverUrl = game.imageUrl
                                        print("Success:")
                                        print(viewModel.gameId)
                                        print(viewModel.gameCoverUrl)
                                        print("")
                                        break
                                        
                                    } else {
                                        print("Can't match the games up")
                                        print(selectedGameName)
                                        print(game.title)
                                        print("")
                                    }
                                }
                            }
                            await viewModel.save()
                            showAlert.toggle()
                            viewModel.gameAttribute.removeAll()
                            viewModel.thoughts.removeAll()
                            postImage = nil
                            pickerItem = nil
                            isImageSelected = false
                            showAttribute.toggle()
                        }
                    }) {
                        Text("Submit")
                    }
                    .foregroundStyle(.black)
                    .fontWeight(.bold)
                    .frame(width: 100, height: 40)
                    .background(Color.darkText)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    
                    Spacer()
                }
                
            }
            .background(Color.darkBackground)
            .overlay {
                if showAlert {
                    confirmationAlert
                }
            }
            .onAppear() {
                viewModel.gameAttribute.removeAll()
                viewModel.thoughts.removeAll()
                postImage = nil
                pickerItem = nil
                isImageSelected = false
                showAttribute = false
                showAlert = false
                Task {
                    viewModel.fetchUsername(for: userId) { result in
                        DispatchQueue.main.async {
                            viewModel.username = result ?? ""
                        }
                    }
                }
            }
            
            .toolbar {
                // Only show the "Done" button when the TextField is focused
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focus = nil }              // <—
                        .opacity(focus == nil ? 0 : 1)          // (optional) hide when not focused
                        .disabled(focus == nil)
                        .foregroundStyle(Color.darkText)
                }
            }
        }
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

            Text(viewModel.errorMessage)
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


#Preview {
    newPost(userId: "preview-user-id")
}

