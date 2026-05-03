//
//  addUpdate.swift
//  NewMyths
//
//  Created by Aaron Berkness on 12/1/24.
//


//
//  addPost.swift
//  ReviewsJournal-Storage
//
//  Created by Aaron Berkness on 8/7/24.
//

import SwiftUI
import PhotosUI
import FirebaseFirestore

struct addPost: View {
    @StateObject var viewModel = addUpdateViewModel()
    
    @State private var pickerItem: PhotosPickerItem?
    @State private var postImage: UIImage? = nil
    @State private var isImageSelected: Bool = false // Track if an image is selected

    @State private var prompt: String = "Quest Name, K/D, or Ranking"
    var choices: [String] = ["Update", "Review"]
    @State var setting: String = "Update"
    
    @State private var showAttribute: Bool = false
    @State private var showAlert = false
    @State private var showDeleteConfirm = false
    
    private let userId: String
    private let gameName: String
    private let gameId: Int
    private let gameCoverUrl: String
    private let existingPost: Post?
    
    @Environment(\.dismiss) var dismiss // Add this line to dismiss the view
    @FocusState private var isTextFieldFocused: Bool

    init(userId: String, gameName: String, gameId: Int, gameCoverUrl: String, existingPost: Post? = nil) {
        self.userId = userId
        self.gameName = gameName
        self.gameId = gameId
        self.gameCoverUrl = gameCoverUrl
        self.existingPost = existingPost
        
        _viewModel         = StateObject(wrappedValue: addUpdateViewModel(existing: existingPost))
        _setting           = State(initialValue: existingPost?.postType ?? "Update")
        _showAttribute     = State(initialValue: (existingPost?.postType == "Review") || !(existingPost?.gameAttribute?.isEmpty ?? true))
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    Spacer()
                    if viewModel.postExists {
                        Button(role: .destructive) {          // coloured red automatically (iOS 15+)
                            showDeleteConfirm = true           // ② see next section
                        } label: {
                            Image(systemName: "trash.circle.fill")
                                .font(.title)
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, 20)
                        .padding(.top, 10)
                    }
                }
                
                Text(gameName)
                    .font(.title)
                    .bold()
                    .foregroundColor(Color.darkText)
                    .padding()
                    .transition(.opacity)


                Picker("Setting", selection: $setting) {
                    ForEach(choices, id: \.self) { choice in
                        Text(choice)
                            .foregroundStyle(Color.darkText)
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
                            .focused($isTextFieldFocused) // Bind focus state to the TextField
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


                Divider()
                    .frame(width: 375)
                
                TextField("Thoughts", text: $viewModel.thoughts, axis: .vertical)
                    .focused($isTextFieldFocused) // Bind focus state to the TextField
                    .lineLimit(5...5)
                    .padding()
                    .foregroundStyle(Color.darkText)
                    .textFieldStyle(.plain)



                if !isImageSelected {
                    PhotosPicker(selection: $pickerItem,
                                 matching: .images,
                                 photoLibrary: .shared()) {
                        Label("Add Photo", systemImage: "photo")
                            .foregroundStyle(Color.darkText)
                    }
                    .onChange(of: pickerItem) {
                        Task {
                            if let data = try? await pickerItem?.loadTransferable(type: Data.self),
                               let uiImg = UIImage(data: data) {
                                postImage = uiImg
                                isImageSelected = true // Image selected, show the X button
                            }
                        }
                    }
                    .padding(.bottom, 30)
                } else {
                    
                    // Display the selected image with GeometryReader to adjust X button position
                    ZStack {
                        Image(uiImage: postImage!)
                            .resizable()
                            .scaledToFit() // Ensures the image scales nicely
                            .clipShape(RoundedRectangle(cornerRadius: 20)) // Rounded corners
                        // X button in the top-right corner, relative to the image size
                        Button(action: {
                            postImage = nil // Remove the image
                            pickerItem = nil
                            isImageSelected = false // Show the Add Photo button again
                        }) {
                            Image(systemName: "xmark")
                                .foregroundColor(.white) // Red X button
                                .font(.system(size: 24)) // Adjust size of the button
                                .padding(8) // Padding around the button
                        }
                        .position(x: 360, y: 20) // Position button at top-right corner of image
                    }
                    .frame(height: 200) // You can adjust the image height to fit your design
                }

                
                Spacer()
                
                
                Button(action: {
                    Task {
                        viewModel.gameName = gameName
                        viewModel.postType = setting
                        viewModel.gameId = String(gameId)
                        viewModel.gameCoverUrl = gameCoverUrl
                        viewModel.postImage = postImage

                        await viewModel.save()
                        
                        showAlert.toggle()
                        viewModel.gameAttribute.removeAll()
                        viewModel.thoughts.removeAll()
                        showAttribute.toggle()
                        postImage = nil
                        pickerItem = nil
                        isImageSelected = false
                    }
                }) {
                    Text("Submit")
                }
                .foregroundStyle(Color.darkBackground)
                .fontWeight(.bold)
                .frame(width: 100, height: 40)
                .background(Color.darkText)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                
                Spacer()
                
            }
            .background(Color.darkBackground)
            .overlay(
                showAlert ? confirmationAlert : nil
            )
            .onAppear() {
                Task {
                    viewModel.fetchUsername(for: userId) { result in
                        if let result = result {
                            viewModel.username = result
                        } else {
                            viewModel.username = ""
                        }
                        
                        if existingPost == nil {
                            viewModel.gameId       = String(gameId)
                            viewModel.gameName     = gameName
                            viewModel.gameCoverUrl = gameCoverUrl
                            viewModel.gameAttribute = ""
                            viewModel.thoughts      = ""
                            showAttribute = false
                            
                            postImage = nil
                            pickerItem = nil
                            isImageSelected = false
                            showAlert = false
                        }

                    }
                }
            }
            .onReceive(viewModel.$isDeleted) { deleted in
                if deleted { dismiss() }
            }
            .confirmationDialog(
                "Delete this post?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    Task { await viewModel.delete() }
                }
                Button("Cancel", role: .cancel) { }
            }

        }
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
    
    
    var confirmationAlert: some View {
        VStack(spacing: 20) {
            
            HStack {
                Spacer()
                
                Button(action: {
                    // Dismiss both the alert and the addPost view
                    dismiss()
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
    addPost(userId: "preview-user-id", gameName: "Witcher 3: Wild Hunt", gameId: 1942, gameCoverUrl: "", existingPost: nil)
}
