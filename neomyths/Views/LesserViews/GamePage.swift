//
//  GamePage.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/24/24.
//

import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct GamePage: View {
    @StateObject private var viewModel: GamePageViewModel
    
    @Environment(\.dismiss) private var dismiss // This dismisses the view when the back button is tapped
    @State private var isShowingOptions = false
    
    // Picker labels → subcollection keys
    private let choiceMap: [String: String] = [
        "Mine":    "myPosts",
        "Friends": "feed"
    ]
    private let choices = ["Mine", "Friends"]
    @State private var setting: String = "Mine"   // UI label
    var settingKey: String {
        choiceMap[setting] ?? "feed"              // convert label → key
    }

    @State private var showAlert = false
    @State private var goToAddPost = false
    @State private var selectedURL: URL?
    
    var tabIndex: Int  // e.g. Library tab
    var Id: Int
    var gameName: String
    var gameCover: String
    var userId: String
    var releaseDate: Int?
    
    init(tabIndex: Int,
         Id: Int,
         gameName: String,
         gameCover: String,
         userId: String,
         releaseDate: Int?)
    {
        self.tabIndex  = tabIndex
        self.Id        = Id
        self.gameName  = gameName
        self.gameCover = gameCover
        self.userId    = userId
        self.releaseDate = releaseDate

        // 👇 GamePageViewModel now takes BOTH userId and gameId (as String)
        _viewModel = StateObject(
            wrappedValue: GamePageViewModel(
                gameId:  String(Id)
            )
        )
    }

    var body: some View {
        NavigationStack {
            VStack {
                ScrollView {
                    
                    HStack {
                        
                        if !gameCover.isEmpty {
                            if let url = URL(string: gameCover.replacingOccurrences(of: "t_thumb", with: "t_cover_big_2x")) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 135, height: 192)
                                        .cornerRadius(5)
                                        .shadow(radius: 15)
                                        .padding()
                                } placeholder: {
                                    ProgressView() // Placeholder while the image loads
                                        .frame(width: 135, height: 192)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 5)
                                                .stroke(Color.gray, lineWidth: 1) // Set border color and width
                                        )
                                        .padding()
                                }
                            } else {
                                Text("Invalid URL")
                            }
                        } else {
                            Text("No image available")
                        }
                        
                        VStack {
                            Text(gameName)
                                .font(.headline)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top)
                            
                            if let secs = viewModel.releaseDate {
                                let date = Date(timeIntervalSince1970: TimeInterval(secs))
                                Text("Release Date: \(date.formatted(.dateTime.year().month().day()))")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundStyle(Color.darkText.opacity(0.5))
                                    .font(.caption)
                            } else {
                                Text("Release TBA")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundStyle(Color.darkText.opacity(0.5))
                                    .font(.caption)
                            }
                            
                            Text("Average Review: \(Int(viewModel.rating.rounded()))")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .foregroundStyle(Color.darkText.opacity(0.5))
                                .font(.caption)
                            
                            // --------------------------------------
                            
                            Text("Time to Beat")
                                .font(.subheadline)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 5)

                            if viewModel.rushHours > 0 {
                                Text("Rush: \(String(format: "%.1f", viewModel.rushHours)) hours")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundStyle(Color.darkText.opacity(0.5))
                                    .font(.caption)
                            }

                            if viewModel.mainHours > 0 {
                                Text("Main Story: \(String(format: "%.1f", viewModel.mainHours)) hours")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundStyle(Color.darkText.opacity(0.5))
                                    .font(.caption)
                            }

                            if viewModel.completionHours > 0 {
                                Text("100% Completion: \(String(format: "%.1f", viewModel.completionHours)) hours")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundStyle(Color.darkText.opacity(0.5))
                                    .font(.caption)
                            }

                            if viewModel.ttbVotes > 0 {
                                Text("Based on \(viewModel.ttbVotes) user submissions")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundStyle(Color.darkText.opacity(0.5))
                                    .font(.caption2)
                                    .italic()
                                    .padding(.top, 2)
                            } else {
                                Text("No User Submissions Yet")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundStyle(Color.darkText.opacity(0.5))
                                    .font(.caption2)
                                    .italic()
                                    .padding(.top, 2)
                            }
                            
                            Spacer()
                        }
                        
                    }
                    
                    Divider()
                        .foregroundStyle(Color.darkText)
                        .padding()
                    
                    if viewModel.summary.isEmpty {
                      // placeholder skeleton
                      Text("Loading summary…")
                        .padding(.horizontal)
                        .padding(.bottom)
                        .redacted(reason: .placeholder)
                        .frame(minHeight: 200, alignment: .topLeading)

                    } else {
                      Text(viewModel.summary)
                        .font(.caption)
                        .padding(.horizontal)
                        .padding(.bottom)
                        .frame(minHeight: 150, alignment: .topLeading)
                    }
                    
                    Text("Screenshots")
                        .font(.subheadline)
                        .bold()
                    
                    ScrollView(.horizontal) {
                        HStack(spacing: 12) {
                            ForEach(viewModel.screenshotURLs, id: \.self) { link in
                                AsyncImage(url: URL(string: link)) { phase in
                                    switch phase {
                                    case .success(let img):
                                        img.resizable()
                                           .scaledToFill()
                                           .frame(width: 200, height: 112)
                                           .clipped()
                                           .cornerRadius(8)
                                    case .empty:
                                        ProgressView()
                                            .frame(width: 200, height: 112)
                                            .cornerRadius(8)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(Color.gray, lineWidth: 1) // Set border color and width
                                            )
                                    default:
                                        Image(systemName: "photo")
                                            .frame(width: 200, height: 112)
                                            .cornerRadius(8)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(Color.gray, lineWidth: 1) // Set border color and width
                                            )
                                    }
                                }
                                .onTapGesture {               // 👈 set the selection
                                    if let url = URL(string: link) {
                                        selectedURL = url
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 5)

                    Text("YouTube")
                        .font(.subheadline)
                        .bold()
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Array(zip(viewModel.youtubeIDs, viewModel.youtubeThumbs)), id: \.0) { id, thumb in
                                Link(destination: URL(string: "https://youtu.be/\(id)")!) {
                                    AsyncImage(url: thumb) { phase in
                                        switch phase {
                                        case .success(let img):
                                            img.resizable()
                                                .scaledToFill()
                                               .frame(width: 200, height: 112)
                                               .cornerRadius(8)
                                        case .empty:
                                            ProgressView()
                                                .frame(width: 200, height: 112)
                                                .cornerRadius(8)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .stroke(Color.gray, lineWidth: 1) // Set border color and width
                                                )
                                        default:
                                            Image(systemName: "video")
                                                .frame(width: 200, height: 112)
                                                .cornerRadius(8)
                                                .background(Color.gray.opacity(0.2))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .stroke(Color.gray, lineWidth: 1) // Set border color and width
                                                )
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 15)

                    Divider()
                        .foregroundStyle(Color.darkText)
                        .padding()

                    VStack {
                        // Picker ────────────────────────────────────────────
                        Picker("Feed type", selection: $setting) {
                            ForEach(choices, id: \.self) { Text($0.capitalized) }
                        }
                        .pickerStyle(.segmented)
//                        .frame(width: .infinity)
                        .padding(.horizontal, 15)
                        .padding(.bottom, 10)

                        // Posts list ───────────────────────────────────────
                        if !viewModel.posts.isEmpty {
                            PostsSection(posts: viewModel.posts)
                                .shadow(radius: 10)
                                .padding(8)
                        }
                    }
                    // 🟢 Start listener
                    .onAppear {
                        viewModel.startListening(choice: settingKey, userId: userId)
                    }
                    // 🔴 Stop listener
                    .onDisappear {
                        viewModel.stopListening()
                    }
                    .onChange(of: settingKey) {
                        viewModel.startListening(choice: settingKey, userId: userId)
                    }

                    
// ---------------------- End of Card View VStack -----------------
                    
                }
                .navigationDestination(isPresented: $goToAddPost) {
                    addPost(userId: userId, gameName: gameName, gameId: Id, gameCoverUrl: gameCover)
                }
                .onAppear {
                    viewModel.fetchGamePageData(id: Id)
                    viewModel.fetchTimeToBeat(for: Id)
                }
                .background(Color.darkBackground)
                .foregroundStyle(Color.darkText)
            }
            .scrollContentBackground(.hidden)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    backButton
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    optionsButton
                }
            }
            .sheet(isPresented: $isShowingOptions) {
                optionsSheet
                    .presentationDetents([.medium]) // Sets to half sheet
//                    .presentationDragIndicator(.visible) // Adds a drag indicator to the sheet
                    .presentationBackground(Color.black.opacity(0))
            }
            .fullScreenCover(item: $selectedURL) { url in
                FullScreenImageViewer(imageURL: promoteToHighRes(url))
            }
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
    }
// --------------------- End of main view ------------------------
    
// I really wanted this to be a view that I call in but
// Swift is really fighting me on it, so it stays here.
    
    
    var backButton: some View {
        Button(action: {
            // Action for the back button
            print("Back button tapped")
            dismiss() // This will pop the current view and go back to the previous view
        }) {
            Image(systemName: "arrow.left") // Back arrow icon
                .font(.subheadline)
                .padding()
                .foregroundStyle(Color.darkText)
        }
    }

    var optionsButton: some View {
        Button(action: {
            // Show more options
            isShowingOptions.toggle()
        }) {
            Image(systemName: "ellipsis") // Three dots icon
                .font(.subheadline)
                .padding()
                .foregroundStyle(Color.darkText)
        }
    }

    
    // Might have to make this a lesser view that gets called in
    var optionsSheet: some View {
        NavigationStack {
            Spacer()
            
            VStack(spacing: 20) {
                ZStack {
                    // Add To Library Button
                    if !showAlert {
                        
                        HStack {
                            Image(systemName: "plus.circle")
                            Text("Add To Library")
                            Spacer()
                        }
                        .onTapGesture {
                            viewModel.gameId = String(Id)
                            viewModel.title = gameName
                            viewModel.imageUrl = gameCover.replacingOccurrences(of: "t_cover_big", with: "t_thumb")
                            withAnimation { // Animate the transition
                                showAlert = true
                            }
                        }
                        .transition(.opacity) // Fade out the button smoothly
                    }
                    
                    // Add to Library Alert
                    if showAlert {
                        customAlert
                            .transition(.opacity) // Slide in from the top
                            .zIndex(1) // Ensure the alert is always on top
                    }
                }
                
                Divider()
                    .background(Color.darkText)

                // Add Post Button (this stays the same)
                Button {
                    isShowingOptions = false
                    goToAddPost = true
                } label: {
                    HStack {
                        Image(systemName: "square.and.pencil.circle")
                        Text("Add Post")
                        Spacer()
                    }
                }

                Divider()
                    .background(Color.darkText)
                
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share")
                    Spacer()
                }
                
            }
            .padding()
            .background(Color.darkBackground)
            .foregroundStyle(Color.darkText)
            .cornerRadius(15)
            .shadow(radius: 10)
            .frame(maxWidth: 350)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.black.opacity(0.2), lineWidth: 1)
            )
            .animation(.easeInOut(duration: 0.3), value: showAlert) // Smooth animation for transitions
            
            
            Button {
                isShowingOptions = false
            } label: {
                HStack {
                    Spacer()
                    Text("Done")
                    Spacer()
                }
            }
            .padding()
            .background(Color.darkBackground)
            .foregroundStyle(Color.darkText)
            .cornerRadius(15)
            .shadow(radius: 10)
            .frame(maxWidth: 350)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.black.opacity(0.2), lineWidth: 1)
            )
            .animation(.easeInOut(duration: 0.3), value: showAlert) // Smooth animation for transitions
            
        }
    }

    
// --------------------- Start of custom alert ------------------------
    
    var customAlert: some View {
        VStack(spacing: 10) {
            ZStack {
                Text("Add to Library")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                HStack {
                    Spacer()
                    
                    Button(action: {
                        showAlert = false // Close the modal
                    }) {
                        Image(systemName: "xmark")
                            .foregroundStyle(Color.black)
                    }
                }
            }
            
            
            
            Text("Do you want to add this game to your library?")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.black)
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
            

            Button(action: {
                viewModel.save(choice: "current", releaseDate: releaseDate)
                showAlert = false
            }) {
                HStack {
                    Text("Currently Playing")
                    Spacer()
                    Image(systemName: "plus.circle")
                }
                .foregroundStyle(Color.black)
            }
            
            Divider()

            Button(action: {
                viewModel.save(choice: "next", releaseDate: releaseDate)
                showAlert = false
            }) {
                HStack {
                    Text("Next Up")
                    Spacer()
                    Image(systemName: "plus.circle")
                }
                .foregroundStyle(Color.black)
            }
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
    
    /// Replace an IGDB size token with a higher-res one. Falls back to original URL.
    func promoteToHighRes(_ url: URL) -> URL {
        let s = url.absoluteString
        // Common IGDB size tokens you might have saved
        let lowSizes = ["t_thumb", "t_screenshot_med", "t_cover_big", "t_720p"]
        for token in lowSizes where s.contains(token) {
            let hi = s.replacingOccurrences(of: token, with: "t_screenshot_huge")
            return URL(string: hi) ?? url
        }
        return url
    }
}

#Preview {
    GamePage(tabIndex: 1, Id: 1942, gameName: "The Witcher 3: Wild Hunt", gameCover: "https://images.igdb.com/igdb/image/upload/t_thumb/co670h.jpg", userId: "preview-user-id", releaseDate: 1447027200)
}
