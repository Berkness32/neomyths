//
//  CardViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 6/4/25.
//
import FirebaseAuth
import FirebaseFirestore
import SwiftUI

@MainActor
final class CardViewModel: ObservableObject {
    // ——— Published ———
    @Published var didLike: Bool
    @Published var likeCount: Int
    
    @Published var commentText = ""
    @Published var comments    : [Comment] = []
    @Published var isSending   = false

    // ——— Internals ———
    private let db       = Firestore.firestore()
    private var listener : ListenerRegistration?
    private var commentsListener : ListenerRegistration?
    private let postId   : String
    private let uid      : String
    private let username : String

    /// *Synchronous* initialiser
    init(post: Post,
         didLikeSeed: Bool? = nil)
    {
        // basic IDs
        self.postId  = post.id
        let user     = Auth.auth().currentUser
        self.uid     = user?.uid ?? "unknown"
        self.username = user?.displayName ?? "Anonymous"

        // seed UI
        self.likeCount = post.likeCount ?? 0
        self.didLike   = didLikeSeed ?? false

        // 1️⃣ Live listener on *my* like-doc for this post
        let likeDocRef = db.document("posts/\(postId)/likes/\(uid)")
        listener = likeDocRef.addSnapshotListener { [weak self] snap, _ in
            self?.didLike = snap?.exists ?? false
        }

        // 2️⃣ One-time seed if caller didn’t know yet
        if didLikeSeed == nil {
            Task {                               // background !
                do {
                    let snap = try await likeDocRef.getDocument()
                    await MainActor.run {        // hop back to UI thread
                        self.didLike = snap.exists
                    }
                } catch {
                    print("Failed to fetch like doc:", error)
                }
            }
        }
    }

    deinit {
        listener?.remove()
        commentsListener?.remove()
    }

    @MainActor
    func toggleLike() async {
        let postRef = db.document("posts/\(postId)")
        let likeRef = postRef.collection("likes").document(uid)

        do {
            _ = try await db.runTransaction { txn, errPtr in
                do {
                    // 1 read current likeCount
                    let postSnap = try txn.getDocument(postRef)
                    var count = postSnap.data()?["likeCount"] as? Int ?? 0

                    // 2 like ↔︎ unlike
                    if try txn.getDocument(likeRef).exists {
                        count -= 1
                        txn.deleteDocument(likeRef)
                        Task { @MainActor in
                            self.didLike = false
                        }
                    } else {
                        count += 1
                        txn.setData([
                            "username"  : self.username,
                            "timestamp" : FieldValue.serverTimestamp()
                        ], forDocument: likeRef)
                        Task { @MainActor in
                            self.didLike = true
                        }
                    }

                    // 3 update count
                    txn.updateData(["likeCount": count], forDocument: postRef)
                    Task { @MainActor in
                        self.likeCount = count
                    }// ← refresh UI

                } catch {
                    errPtr?.pointee = error as NSError        // rollback
                }
                return nil
            }
        } catch {
            print("🔥 transaction failed:", error)
        }
    }
    
    // MARK: Comments live-update
    func startListeningToComments() {
        let q = db.collection("posts/\(postId)/comments")
            .order(by: "timestamp", descending: false)   // oldest → newest
        commentsListener = q.addSnapshotListener { [weak self] snap, _ in
            guard let docs = snap?.documents else { return }
            self?.comments = docs.compactMap { try? $0.data(as: Comment.self) }
        }
    }
    
    func stopListeningToComments() { commentsListener?.remove() }
    
    // MARK: Add a comment
    func sendComment() async {
        guard !commentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        isSending = true
        defer { isSending = false }
        
        let new = Comment(uid: uid,
                          username: username,
                          body: commentText.trimmingCharacters(in: .whitespacesAndNewlines))
        do {
            try db
                .collection("posts/\(postId)/comments")
                .addDocument(from: new)
            commentText = ""                // clear the text-field
        } catch {
            print("❌ Failed to send comment:", error)
        }
    }

}


