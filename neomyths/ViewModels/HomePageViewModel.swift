//
//  HomePageViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 4/29/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth
import SwiftUI

@MainActor
final class HomePageViewModel: ObservableObject {
    // 1️⃣  Now we expose just the IDs
    @Published var postIds: [String] = []
    @Published var posts: [Post] = []
    @Published var isRefreshing = false

    private let userId: String
    private var feedListener: ListenerRegistration?
    private let db = Firestore.firestore()

    init(userId: String) {
        self.userId = userId
        listenToFeed()
    }

    func startFeedListener() {   // <-- PUBLIC
        // Call the private helper
        listenToFeed()
    }
    
    func stopFeedListener() {    // optional
        feedListener?.remove()
        feedListener = nil
    }

    private func listenToFeed() {
        // Remove any old listener
        feedListener?.remove()

        feedListener = db.collection("users")
            .document(userId)
            .collection("feed")                // or "myPosts"
            .order(by: "createdDate", descending: true)
            .addSnapshotListener { [weak self] snap, error in
                guard let self else { return }

                if let error {                         // Firestore error
                    print("❌ Feed error:", error.localizedDescription)
                    return
                }

                let ids = snap?.documents.map { $0.documentID } ?? []
                Task { await self.updatePosts(from: ids) } // ⬅️  fetch posts
            }
    }

    @MainActor
    func refreshData() async {
        isRefreshing = true

        do {
            let snap = try await db.collection("users")
                .document(userId)
                .collection("feed")
                .order(by: "createdDate", descending: true)
                .getDocuments()

            let ids = snap.documents.map { $0.documentID }
            await updatePosts(from: ids)
        } catch {
            print("❌ Refresh error:", error)
        }

        isRefreshing = false
    }
    
    /// Fetches `/posts/{id}` for every id and updates `postIds` & `posts`
    @MainActor
    private func updatePosts(from ids: [String]) async {
        // Update ID list immediately so UI can react (e.g. show placeholders)
        self.postIds = ids

        // Firestore "in" query — limited to 10 IDs; chunk if needed
        var fetched: [Post] = []

        for chunk in ids.chunked(into: 10) {
            do {
                let snap = try await db.collection("posts")
                    .whereField(FieldPath.documentID(), in: chunk)
                    .getDocuments()

                let posts = snap.documents.compactMap { try? $0.data(as: Post.self) }
                fetched += posts
            } catch {
                print("⚠️ Failed chunk fetch:", error)
            }
        }

        // Sort to match feed order and publish
        self.posts = fetched.sorted { ids.firstIndex(of: $0.id)! <
                                     ids.firstIndex(of: $1.id)! }
    }

}

