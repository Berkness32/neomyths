//
//  PostsSection.swift
//  NewMyths
//
//  Created by Aaron Berkness on 6/5/25.
//
import SwiftUI

struct PostsSection: View {
    @StateObject var viewModel = PostsViewModel()
    
    let posts: [Post]
    @State private var editingPost: Post?
    
    var body: some View {
        
        
        ScrollView {
            VStack(spacing: 15) {
                
                ForEach(posts) { post in
                    
                    Button {
                          if viewModel.isCurrentUser(post.userId) {
                              editingPost = post
                          }
                    } label: {
                        CardView(post: post)
                        .padding()
                        .foregroundStyle(.black)
                        .background(Color.darkText)
                    }
                    
                }
                .cornerRadius(8)
            }
        }
        // When editingPost becomes non-nil the sheet appears
        .sheet(item: $editingPost) { post in
            addPost(                     // or whatever you named it
                userId:       post.userId,
                gameName:     post.gameName,
                gameId:       Int(post.gameId) ?? 0,
                gameCoverUrl: post.gameCoverUrl,
                existingPost: post
            )
        }
        
        
        
    }
}



#Preview {
    PostsSection(posts: [])
}
