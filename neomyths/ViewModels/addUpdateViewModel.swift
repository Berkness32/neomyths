//
//  addUpdateViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/31/24.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage

class addUpdateViewModel: ObservableObject {
    @Published var postId = UUID().uuidString
    @Published var gameId = ""
    @Published var username = ""
    @Published var gameName = ""
    @Published var postType = ""
    @Published var gameAttribute = ""
    @Published var thoughts = ""
    @Published var gameCoverUrl = ""
    @Published var postImage: UIImage?
    
    @Published var errorMessage = "Update Successful"
    @Published var postExists: Bool = false
    @Published var isDeleted = false          // let the view know it should dismiss

    
    init(existing post: Post? = nil) {
        if let post {
            // editing
            
            postId          = post.id
            gameId          = post.gameId
            username        = post.username
            gameName        = post.gameName
            postType        = post.postType
            gameAttribute   = post.gameAttribute ?? ""
            thoughts        = post.thoughts
            gameCoverUrl    = post.gameCoverUrl
            postExists      = true
            // post.imageUrl is fetched only if you want to preview it
        }
    }
    
    func save() async {
        guard validate() else {
            return
        }
        // Get current user id
        guard let uId = Auth.auth().currentUser?.uid else {
            errorMessage = "You must be logged in"
            return
        }
        
        
        // Create model
        let db = Firestore.firestore()
        
        var imageUrl: String? = nil
        
        if let img = postImage {
            do {
                imageUrl = try await uploadAndGetURL(for: img, postID: postId).absoluteString
            } catch {
                print("Image upload failed:", error)
            }
        }
        
        let newPost = Post(id: postId, userId: uId, username: username, gameId: gameId, gameName: gameName, postType: postType, gameAttribute: gameAttribute, thoughts: thoughts, createdDate: Date().timeIntervalSince1970, gameCoverUrl: gameCoverUrl, imageUrl: imageUrl, likeCount: 0)
        
        
        // Save model
        do {
            if postExists {
                try await db.collection("posts")
                    .document(postId)
                    .updateData(newPost.asDictionary())
            } else {
                try await db.collection("posts")
                    .document(postId)
                    .setData(newPost.asDictionary())    
            }
            
        } catch {
            print("Error saving post:", error)
            await MainActor.run {
                self.errorMessage = "Error saving post: \(error.localizedDescription)"
            }

        }
    }
    
    func fetchUsername(for userId: String, completion: @escaping (String?) -> Void) {
        let db = Firestore.firestore()

        db.collection("usernames").document(userId).getDocument { document, error in
            if let error = error {
                print("Error fetching user document: \(error.localizedDescription)")
                completion(nil)
                return
            }

            guard let document = document, document.exists,
                  let data = document.data(),
                  let username = data["username"] as? String else {
                print("User document does not exist or missing 'username'")
                completion(nil)
                return
            }

            completion(username)
        }
    }

    private func validate() -> Bool {
        guard !gameId.isEmpty,
              !username.isEmpty,
              !gameName.isEmpty,
              !postType.isEmpty,
              !thoughts.isEmpty,
              !gameCoverUrl.isEmpty
        else {
            DispatchQueue.main.async {
                self.errorMessage = "All fields are required."
            }
            return false
        }
        
        guard gameName != "Empty Game Name"
        else {
            return false
        }
        
        return true
    }
    
    func uploadAndGetURL(for image: UIImage, postID: String) async throws -> URL {
        let data = image.jpegData(compressionQuality: 0.8)!
        // Path: users/<uid>/posts/<postID>/photo.jpg
        let ref = Storage.storage()
            .reference()
            .child("users/\(Auth.auth().currentUser!.uid)/posts/\(postID)/photo.jpg")

        _ = try await ref.putDataAsync(data)          // async/await API
        return try await ref.downloadURL()            // returns HTTPS URL
    }
    
    @MainActor
    func delete() async {
        // Make sure the current user really owns the post
        guard let uId = Auth.auth().currentUser?.uid else {
            errorMessage = "You must be logged in"
            return
        }

        let db  = Firestore.firestore()
        let ref = db.collection("posts").document(postId)

        do {
            // 1) Delete the post document
            try await ref.delete()

            // 2) Remove the associated image in Storage (ignore if it’s missing)
            let imgRef = Storage.storage()
                .reference()
                .child("users/\(uId)/posts/\(postId)/photo.jpg")
            try? await imgRef.delete()           // failure here isn’t critical

            // 3) (Optional) delete sub-collections such as likes
            // Firestore won’t remove sub-collections automatically.
            // If you store likes under `posts/<postId>/likes`, you can:
            /*
            let likes = try await db.collection("posts")
                                   .document(postId)
                                   .collection("likes")
                                   .getDocuments()
            for doc in likes.documents {
                try await doc.reference.delete()
            }
            */

            // 4) Notify the UI
            isDeleted = true

        } catch {
            print("Error deleting post:", error)
            errorMessage = "Delete failed: \(error.localizedDescription)"
        }
    }
}


