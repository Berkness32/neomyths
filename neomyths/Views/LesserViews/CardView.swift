//
//  CardView.swift
//  ReviewsJournal-Storage
//
//  Created by Aaron Berkness on 8/7/24.
//

import SwiftUI
import FirebaseStorage

struct CardView: View {
    let post: Post                      // 💡 single source of truth

    // If you already have the like-counter values, inject them here.
    // In this snippet we leave the like-handling out for clarity.
    // @StateObject private var vm: CardViewModel
    @StateObject private var vm: CardViewModel
    
    @State var showComments: Bool = false

    init(post: Post) {
        self.post = post
        _vm = StateObject(
            wrappedValue: CardViewModel(post: post,
                                        didLikeSeed: nil))
    }
    // body … use vm.didLike / vm.likeCount for the heart

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            // ——— Header row ———
            if post.gameName == "3232" {                     // controller icon case
                HStack {
                    Image(systemName: "gamecontroller")
                    Text(post.gameAttribute ?? "")
                }
                .padding(.vertical, 5)

            } else {                                         // normal cover + name
                HStack {
                    // Cover art
                    if let url = post.coverMedURL {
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

                    // Game name
                    Text(post.gameName)
                        .multilineTextAlignment(.leading)

                    Spacer()

                    // Review score badge
                    if post.postType == "Review",
                       let attr = post.gameAttribute, !attr.isEmpty {
                        Text(attr)
                            .frame(width: 40, height: 40)
                            .font(.subheadline)
                            .bold()
                            .foregroundStyle(.black)
                            .background(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(Color.black, lineWidth: 2)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.darkAccent2, Color.darkAccent3],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                    }
                }
            }

            // ——— Update posts show the attribute below the header ———
            if post.postType == "Update",
               let attr = post.gameAttribute, !attr.isEmpty {
                Text(attr)
                    .font(.subheadline)
                    .padding(.top, 5)
            }

            // ——— Thoughts ———
            Text(post.thoughts)
                .font(.caption)
                .multilineTextAlignment(.leading)
                .padding(.vertical, 5)

            // ——— Screenshot ———
            if let urlString = post.imageUrl,
               let url       = URL(string: urlString),
               !urlString.isEmpty {
                ZStack {
                    Color.gray.opacity(0.1)
                        .frame(minHeight: 200, maxHeight: 250)

                    AsyncImage(url: url) { image in
                        image.resizable()
                             .scaledToFit()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(minHeight: 200, maxHeight: 250)
                }
            }

            // ——— Footer (username + date) ———
            HStack {
                Text(post.username)
                    .font(.caption2)
                Spacer()
                Text(post.createdDateFormatted)   // helper from extension
                    .font(.caption2)
            }
            .padding(.bottom, 3)

            Divider().background(Color.black)

            // ——— Action bar (heart + comment bubble) ———
            HStack {
                Button {
                    Task {
                        await vm.toggleLike()
                    }
                } label: {
                    Image(systemName: vm.didLike ? "heart.fill" : "heart")
                        .padding(.leading)
                        .foregroundStyle(.black)
                    
                    if vm.didLike {
                        Text("\(vm.likeCount)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()
                
                Button {
                    showComments = true
                } label: {
                    Image(systemName: "bubble")
                        .padding(.trailing)
                }
            }
        }
        .sheet(isPresented: $showComments) {
            CommentsSheet(viewModel: vm)
        }
    }


    
    func loadScreenshot(from url: String) -> some View {
        // Use AsyncImage to load screenshot
        AsyncImage(url: URL(string: url)) { image in
            image.resizable()
                .scaledToFit()
        } placeholder: {
            ProgressView()
        }
    }
}

#Preview {
    CardView(post: Post(
        id: "post_001",
        userId: "user_42",
        username: "aaron.berkness",
        gameId: "1234",
        gameName: "The Legend of Zelda: Tears of the Kingdom",
        postType: "Review",
        gameAttribute: "10",          // e.g. score out of 10
        thoughts: """
                An incredible follow-up that expands on everything \
                I loved about BotW. Exploration is deeper, puzzles \
                are smarter, and the sky islands feel magical.
                """,
        createdDate: Date().timeIntervalSince1970,
        gameCoverUrl:
            "https://images.igdb.com/igdb/image/upload/t_thumb/co6ddq.jpg",
        imageUrl: nil,
        likeCount: 1
    )
    )
}
