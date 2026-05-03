//
//  HomePage.swift
//  ReviewsJournal-Storage
//
//  Created by Aaron Berkness on 8/7/24.
//

import SwiftUI
import SwiftData
import FirebaseFirestore

struct HomePage: View {
    @StateObject var viewModel: HomePageViewModel
    @State private var isRefreshing = false

    private let userId: String

    init(userId: String) {
        self.userId = userId
        _viewModel = StateObject(wrappedValue: HomePageViewModel(userId: userId))
    }

    var body: some View {
        
            VStack{
                
                HStack{
                    Text("NeoMyths")
                        .foregroundStyle(Color.darkText)
                        .padding(.leading, 20)
                        
                    Spacer()
                }
                
                ScrollView {
                    VStack(spacing: 15) {
                        
                        // Card view will likely need to start taking
                        // post Id from feed and then do the fetchPost() from
                        // CardView
                        if !viewModel.posts.isEmpty {
                            ForEach(viewModel.posts) { post in
                                CardView(post: post)
                                .padding()
                                .foregroundStyle(.black)
                                .background(Color.darkText)
                            }
                            .cornerRadius(8)
                            .padding(.horizontal, 2)
                            .padding(.vertical, 3)
                        } else {
                            Text("")
                            Text("You have no journal entries yet.")
                                .font(.headline)
                                .foregroundStyle(Color.darkText)
                            Text("")
                            Text("Start by adding a new game to your current library. Then press the + button to add a new entry")
                                .foregroundStyle(Color.darkText)
                        }
                    }
  
                }
                .padding(.top, 10)
                .padding(.horizontal, 10)
                .background(Color.darkBackground)
                .refreshable {
                    await viewModel.refreshData() // Trigger refresh when pulling down
                }
            }
            .background(Color.darkBackground)
            .onAppear {
                viewModel.startFeedListener()
            }
            .onDisappear {
                viewModel.stopFeedListener()
            }

    }
    
}

#Preview {
    
    return HomePage(userId: "preview-user-id")
}
