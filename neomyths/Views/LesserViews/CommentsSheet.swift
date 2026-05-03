//
//  CommentsSheet.swift
//  NewMyths
//
//  Created by Aaron Berkness on 6/24/25.
//
import SwiftUI
import FirebaseFirestore
import FirebaseAuth

/// Full-screen sheet
struct CommentsSheet: View {
    @ObservedObject var viewModel: CardViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                ForEach(viewModel.comments) { c in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(c.username).bold().font(.footnote)
                        Text(c.body)
                        Text(c.timestamp.dateValue(),
                             format: .dateTime.year().month().day().hour().minute())
                          .font(.caption2)
                    }
                    .foregroundStyle(Color.darkText)
                    .padding(.leading, 15)
                    
                    Divider()
                        .foregroundStyle(Color.darkText)
                }
                Spacer()
                
                HStack {
                    TextField("Add a comment…", text: $viewModel.commentText)
                        .textFieldStyle(.plain)    // remove default capsule
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.darkText.opacity(0.5))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.darkText, lineWidth: 1)
                        )
                        .foregroundColor(.black)
                    
                    Button("Send") {
                        Task { await viewModel.sendComment() }
                    }
                    .foregroundStyle(Color.darkText)
                    .disabled(viewModel.isSending || viewModel.commentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding()
            }
            .background(Color.darkBackground)
            .onAppear { viewModel.startListeningToComments() }
            .onDisappear { viewModel.stopListeningToComments() }
            .toolbar {
                ToolbarItem(placement: .principal) { 
                    Text("Comments")
                        .font(.headline)
                        .bold()
                        .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.darkText)
                }
            }
        }
    }
}

#Preview {
    CommentsSheet(viewModel: CardViewModel(post: Post(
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
    )))
}
