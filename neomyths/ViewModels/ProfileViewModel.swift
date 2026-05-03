//
//  ProfileViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/31/24.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

class ProfileViewModel: ObservableObject {
    @Published var postIds: [String] = []
    @Published var posts:   [Post]   = []
    @Published var isFollowing: Bool = false
    @Published var errorMessage = "Update Successful"
    @Published var username: String = "Loading..."
    @Published var profilePicURL: URL?
    @Published var profileImage: UIImage?
    @Published var profilePicExists: Bool = false
    private var myPostsListener: ListenerRegistration?
    private let db = Firestore.firestore()

    private let userId: String

    init(userId: String) {
        self.userId = userId
        
    }
    
    enum AuthError: Error { case noUser }
    enum UsernameError: Error { case notFound }
    
    func isCurrentUser(_ userId: String) -> Bool {
        Auth.auth().currentUser?.uid == userId
    }
    
    
    func uploadAndGetURL(for image: UIImage) async throws -> URL {
        let data = image.jpegData(compressionQuality: 0.8)!
        // Path: users/<uid>/posts/<postID>/photo.jpg
        let ref = Storage.storage()
            .reference()
            .child("users/\(Auth.auth().currentUser!.uid)/profilePic.jpg")

        _ = try await ref.putDataAsync(data)          // async/await API
        return try await ref.downloadURL()            // returns HTTPS URL
    }
    
    func saveProfilePic() async {
        
        guard let uId = Auth.auth().currentUser?.uid else {
            errorMessage = "You must be logged in"
            return
        }
        
        // Create model
        let db = Firestore.firestore()
        
        var imageUrl: String? = nil
        
        if let img = profileImage {
            do {
                imageUrl = try await uploadAndGetURL(for: img).absoluteString
            } catch {
                print("Image upload failed:", error)
            }
        }
        
        
        do {
            if profilePicExists {
                try await db.collection("users")
                    .document(uId)
                    .updateData(["profilePicUrl": imageUrl ?? ""])
            } else {
                try await db.collection("users")
                    .document(uId)
                    .setData(["profilePicUrl": imageUrl ?? ""])
            }
            
        } catch {
            print("Error saving post:", error)
            await MainActor.run {
                self.errorMessage = "Error saving post: \(error.localizedDescription)"
            }

        }
    }
    
    func checkForProfilePic() async {
        
        guard let uid = Auth.auth().currentUser?.uid else {
            await MainActor.run {
                self.profilePicExists = false
                self.profilePicURL = nil
            }
            return
        }
        
        let ref = Storage.storage()
            .reference()
            .child("users/\(uid)/profilePic.jpg")

        do {
            // If the file exists, this succeeds; otherwise it throws objectNotFound.
            let url = try await ref.downloadURL()
            await MainActor.run {
                self.profilePicExists = true
                self.profilePicURL = url
            }
        } catch {
            // Optional: check for StorageErrorCode.objectNotFound to distinguish other errors.
            await MainActor.run {
                self.profilePicExists = false
                self.profilePicURL = nil
            }
        }
        
    }


    // MARK: Start listening to users/{uid}/myPosts
    func startListeningToMyPosts() {
        // Clean up any existing listener first
        myPostsListener?.remove()

        myPostsListener = db.collection("users")
            .document(userId)
            .collection("myPosts")
            .order(by: "createdDate", descending: true)
            .addSnapshotListener { [weak self] snap, error in
                guard let self else { return }

                if let error {
                    print("❌ myPosts listener error:", error.localizedDescription)
                    return
                }

                let ids = snap?.documents.map { $0.documentID } ?? []

                // Fire off an async task to load the posts
                Task { await self.updatePosts(from: ids) }
            }
    }

    func stopListeningToMyPosts() {
        myPostsListener?.remove()
        myPostsListener = nil
    }

    /// Fetches /posts/{id} in chunks of ≤10 IDs and updates `posts` + `postIds`
    @MainActor
    private func updatePosts(from ids: [String]) async {
        self.postIds = ids                      // publish IDs immediately

        var fetched: [Post] = []

        for chunk in ids.chunked(into: 10) {    // Firestore “in” query limit = 10
            do {
                let snap = try await db.collection("posts")
                    .whereField(FieldPath.documentID(), in: chunk)
                    .getDocuments()

                let posts = snap.documents.compactMap { try? $0.data(as: Post.self) }
                fetched += posts
            } catch {
                print("⚠️ chunk fetch failed:", error)
            }
        }

        // Preserve myPosts order
        self.posts = fetched.sorted {
            ids.firstIndex(of: $0.id)! < ids.firstIndex(of: $1.id)!
        }
    }



    @MainActor
    func fetchUsername(for userId: String) async throws {
        guard let myUid = Auth.auth().currentUser?.uid else { throw AuthError.noUser }
        
        errorMessage = ""
        let db = Firestore.firestore()

        // Firestore doesn't have native `async` yet, so bridge with `withCheckedThrowingContinuation`
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            db.collection("users")
              .document(myUid)
              .collection("following")
              .document(userId)
              .getDocument { doc, error in

                  if let error = error {
                      self.errorMessage = error.localizedDescription
                      cont.resume(throwing: error)
                      return
                  }

                  if let doc = doc, doc.exists,
                     let data = doc.data(),
                     let name = data["username"] as? String {
                      self.isFollowing = true
                      self.username  = name
                      cont.resume(returning: ())          // ✅ value is `Void`
                      return
                  }

                  // …fallback query…
                  db.collection("usernames")
                    .document(userId)
                    .getDocument { doc, error in
                        if let error = error {
                            self.errorMessage = error.localizedDescription
                            cont.resume(throwing: error)
                            return
                        }

                        guard let doc = doc,
                              let data = doc.data(),
                              let name = data["username"] as? String else {
                            cont.resume(throwing: UsernameError.notFound)
                            return
                        }

                        self.isFollowing = false
                        self.username  = name
                        cont.resume(returning: ())        // ✅ `Void`
                    }
              }
        }

    }
    
    @MainActor                // everything in here runs on the main thread
    func follow(userId: String, username: String) {
        guard let myUserId = Auth.auth().currentUser?.uid else { return }

        let following = Username(id: userId, username: username)
        let db = Firestore.firestore()

        // Convert your model to a dictionary.
        // If `asDictionary()` doesn’t throw, don’t use `try`.
        let data = following.asDictionary()

        db.collection("users")
            .document(myUserId)
            .collection("following")
            .document(userId)
            .setData(data) { [weak self] error in
                if let error = error {
                    self?.errorMessage = "Error saving follow: \(error.localizedDescription)"
                }
            }
    }

    
    func logout() {
        do {
            try Auth.auth().signOut()
        } catch {
            print(error)
        }
    }
    
    @MainActor
    func delete(gameId: String) async {
        errorMessage = ""
        
        guard let uId = Auth.auth().currentUser?.uid else {
            errorMessage = "You must be logged in"
            return
        }

        let db  = Firestore.firestore()
        let ref = db.collection("users").document(uId).collection("favorites").document(gameId)

        do {
            
            try await ref.delete()
            errorMessage = "Game deleted successfully"

        } catch {
            print("Error deleting post:", error)
            errorMessage = "Delete failed: \(error.localizedDescription)"
        }
    }
}
