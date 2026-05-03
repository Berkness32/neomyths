//
//  ProfileView.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/31/24.
//

import SwiftUI
import PhotosUI
import FirebaseFirestore

struct ProfileView: View {
    @StateObject var viewModel:  ProfileViewModel
    @FirestoreQuery var favoriteGames: [LibraryGames]
    @Environment(\.dismiss) private var dismiss

    @State private var showAlert = false
    @State private var isShowingSearch = false
    @State private var showDeleteConfirm = false
    @State private var editFavorites = false
    @State var deleteId: String = ""
    
    @State private var pickerItem: PhotosPickerItem?

    private let userId: String
    private let tabIndex: Int
    
    init(userId: String, tabIndex: Int) {
        self.userId = userId
        self.tabIndex = tabIndex
        self.deleteId = ""
        self._favoriteGames = FirestoreQuery(
            collectionPath: "users/\(userId)/favorites")
        _viewModel = StateObject(wrappedValue: ProfileViewModel(userId: userId))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.darkBackground
                    .ignoresSafeArea()
                
                
                VStack(spacing: 15) {
                    HStack {
                        
                        if viewModel.profilePicExists {
                            
                            if let url = viewModel.profilePicURL {
                                AsyncImage(url: url) { image in
                                    image.resizable()
                                         .scaledToFill()
                                         .frame(width: 45, height: 45)
                                         .cornerRadius(5)
                                } placeholder: {
                                    ProgressView()
                                        .frame(width: 45, height: 45)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 5)
                                                .stroke(Color.gray, lineWidth: 1)
                                        )
                                }
                            } else {
                                Text("No image")
                                    .frame(width: 45, height: 45)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5)
                                            .stroke(Color.gray, lineWidth: 1)
                                    )
                            }

                            
                        } else {
                            
                            // Avatar
                            if viewModel.isCurrentUser(userId) {
                                PhotosPicker(selection: $pickerItem,
                                             matching: .images,
                                             photoLibrary: .shared()) {
                                    Label("", systemImage: "person.crop.circle.fill.badge.plus")
                                        .font(.title)
                                        .foregroundStyle(Color.blue)
                                        .padding()
                                }
                                             .onChange(of: pickerItem) { _, _ in
                                                 Task {
                                                     if let data = try? await pickerItem?.loadTransferable(type: Data.self),
                                                        let uiImg = UIImage(data: data) {
                                                         await MainActor.run {
                                                             viewModel.profileImage = uiImg
                                                         }
                                                     }
                                                 }
                                             }
                                
                            } else {
                                Image(systemName: "person.circle")
                                    .font(.title)
                                    .foregroundStyle(Color.blue)
                                    .padding()
                            }
                        }
                        
                        // Info
                        Text(viewModel.username)
                            .bold()
                            .foregroundStyle(Color.darkText)
                        
                        
                        Spacer()
                        
                        if viewModel.isCurrentUser(userId) {
                            // Sign out
                            Button {
                                viewModel.logout()
                                showAlert.toggle()
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(Color.darkText.opacity(0.5))
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                        .foregroundStyle(Color.darkText)
                                        .bold()
                                }
                            }
                            .padding(10)
                            .frame(width: 85, height: 50)
                        } else if tabIndex != 4 && !viewModel.isFollowing {
                            Button {
                                viewModel.follow(userId: userId, username: viewModel.username)
                                showAlert.toggle()
                                viewModel.isFollowing.toggle()
                            } label: {
                                
                                Text("Follow")
                                    .padding(.vertical, 5)
                                    .padding(.horizontal, 10)
                                    .foregroundStyle(Color.darkText)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .stroke(Color.darkText.opacity(0.5))
                                    }
                                    .padding(.trailing, 10)
                            }
                        }
                        
                    }
                    ScrollView {
                        HStack {
                            Text("Favorites")
                                .bold()
                                .padding(.leading, 10)
                                .foregroundStyle(Color.darkText)
                            Spacer()
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                
                                ForEach(favoriteGames) { game in
                                    ZStack {
                                        NavigationLink(destination: GamePage(
                                            tabIndex: 4,
                                            Id: Int(game.id) ?? 0,
                                            gameName: game.title,
                                            gameCover: game.imageUrl, userId: userId, releaseDate: nil).navigationBarBackButtonHidden(true)) {
                                                FavoriteGame(thumbURL: game.imageUrl)
                                            }
                                        
                                        if editFavorites == true {
                                            Button(role: .destructive) {
                                                deleteId = game.id
                                                showDeleteConfirm = true
                                            } label: {
                                                RoundedRectangle(cornerRadius: 5)
                                                    .stroke(Color.red, lineWidth: 1)
                                                    .frame(width: 90, height: 128)
                                                    .padding(5)
                                            }
                                        }
                                    }

                                }
                                if viewModel.isCurrentUser(userId) && editFavorites == false {
                                    VStack() {          // spacing controlled by Spacers
                                        Spacer()

                                        Button {
                                            isShowingSearch = true
                                        } label: {
                                            Image(systemName: "plus.circle")
                                                .foregroundStyle(Color.darkText)
                                        }
                                        
                                        Spacer()

                                        Rectangle()
                                            .frame(width: 90, height: 1)
                                            .foregroundColor(Color.darkText)
                                        
                                        Spacer()

                                        Button {
                                            editFavorites = true
                                        } label: {
                                            Image(systemName: "minus.circle")
                                                .foregroundStyle(Color.darkText)
                                        }
                                        
                                        
                                        Spacer()
                                    }
                                    .frame(width: 90, height: 128)
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(5)

                                }
                                
                                if editFavorites == true {
                                    Button (action: {
                                        editFavorites = false
                                    }) {
                                        VStack {
                                            Image(systemName: "checkmark.circle")
                                                .frame(width: 90, height: 128)
                                                .background(Color.gray.opacity(0.2))
                                                .cornerRadius(5)
                                        }
                                        .foregroundStyle(Color.darkText)
                                        .padding(5)
                                    }
                                }
                                
                                Spacer()
                            }
                        }
                        
                        Divider()
                            .padding(10)
                        
                        // ——— Header ———
                        if !viewModel.posts.isEmpty {
                            HStack {
                                Text("Posts")
                                    .bold()
                                    .padding(.leading, 10)
                                    .foregroundStyle(Color.darkText)
                                Spacer()
                            }
                            
                            PostsSection(posts: viewModel.posts)
                                .shadow(radius: 10)
                                .padding(8)
                            
                        } else {
                            Text("No posts yet")
                                .foregroundStyle(.secondary)
                                .padding(.top, 20)
                        }
                    }
                }
            }
        }
        .onAppear {
            Task {
                try await viewModel.fetchUsername(for: userId)
                await viewModel.checkForProfilePic()
            }
            viewModel.startListeningToMyPosts()
        }
        .onDisappear {
            viewModel.stopListeningToMyPosts()
        }
        .overlay(
            showAlert ? confirmationAlert : nil
        )
        .confirmationDialog(
            "Delete this game?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                Task { await viewModel.delete(gameId: deleteId) }
            }
            Button("Cancel", role: .cancel) { }
        }
        .sheet(isPresented: $isShowingSearch) {
            GameLibrarySearch(userId: userId, choice: "favorites")
                .presentationDetents([.large]) // Forces the sheet to go full height
        }
        .onReceive(NotificationCenter
            .default
            .publisher(for: .tabReselected)
        ) { notification in
            print("✅ Received .tabReselected notification: \(notification)")
            guard let idx = notification.object as? Int else { return }
            if idx == tabIndex {
                
                /// Second-tap on our Library tab!
                dismiss()
            }
        }
        
    } // Body
    
    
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
    ProfileView(userId: "preview-user-id", tabIndex: 4)
}
