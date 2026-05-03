//
//  GamePageViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 11/13/24.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

class GamePageViewModel: ObservableObject {
    @Published var gameId: String
    @Published var title = ""
    @Published var imageUrl = ""
    @Published var rating = 0.0
    @Published var summary = ""
    @Published var releaseDate: Int?
    
    @Published var mainHours: Double = 0
    @Published var completionHours: Double = 0
    @Published var rushHours: Double = 0
    @Published var ttbVotes: Int = 0

    /*
     Might be a good idea to fetch release date and then check if that is the same
     as the release date that is being passed into the view. If it is not, then
     update it. (Games with future release dates may change their release date).
     Plus it will make it easier to load the release date for favorites and home
     page game clicks. 
     */
    
    @Published var postIds: [String] = []
    @Published var posts:   [Post] = []
    @Published var screenshotURLs: [String] = []
    @Published var youtubeIDs:     [String] = []
    @Published var youtubeThumbs: [URL] = []

    private var listener: ListenerRegistration?
    private let db = Firestore.firestore()

    
    // Inject gameId into the view model to filter posts by game
    init(gameId: String) {
        self.gameId = gameId
    }
    
    func save(choice: String, releaseDate: Int?) {
        // Get current user id
        guard let uId = Auth.auth().currentUser?.uid else {
            return
        }
        
        // 2) Optional Int  →  Optional String
        let releaseString = releaseDate.map { String($0) }   // nil stays nil

        // 3) Build the model
        let game = LibraryGames(
            id: gameId,
            title: title,
            imageUrl: imageUrl,
            gameReleaseDate: releaseString       // <-- String? not Optional(...)
        )
        
        // Save model
        let db = Firestore.firestore()
        
        db.collection("users")
            .document(uId)
            .collection(choice)
            .document(gameId) // Might want this to be game name
            .setData(game.asDictionary())
    }
    

    func fetchGamePageData(id: Int) {
        let url = URL(string: "https://api.igdb.com/v4/games")!
        var requestHeader = URLRequest(url: url)
        requestHeader.httpBody = """
        fields aggregated_rating, summary, first_release_date,
               screenshots.*,
               videos.*;
        where id = \(id);
        """.data(using: .utf8)

        requestHeader.httpMethod = "POST"
        requestHeader.setValue(Secrets.igdbClientID, forHTTPHeaderField: "Client-ID")
        requestHeader.setValue("Bearer \(Secrets.igdbAccessToken)", forHTTPHeaderField: "Authorization")
        requestHeader.setValue("application/json", forHTTPHeaderField: "Accept")

        URLSession.shared.dataTask(with: requestHeader) { [weak self] data, response, error in
            if let error = error {
                print("Error: \(error)")
                return
            }
            
            guard let data = data else {
                print("No data returned")
                return
            }
            
            do {
                if let json  = try JSONSerialization.jsonObject(with: data) as? [[String: Any]],
                   let game  = json.first {

                    DispatchQueue.main.async { [weak self] in
                        guard let self = self else { return }

                        self.rating  = game["aggregated_rating"] as? Double ?? 0.0
                        self.summary = (game["summary"] as? String) ?? "No summary available."
                        self.releaseDate = game["first_release_date"] as? Int ?? 0

                        if let shots = game["screenshots"] as? [[String: Any]] {
                            let ids = shots.compactMap { $0["image_id"] as? String }
                            self.screenshotURLs = ids.map {
                                "https://images.igdb.com/igdb/image/upload/t_screenshot_med/\($0).jpg"
                            }
                        }
                        
                        if let vids = game["videos"] as? [[String: Any]] {
                            let ids = vids.compactMap { $0["video_id"] as? String }
                            self.youtubeIDs    = ids                       // keep raw IDs for links
                            self.youtubeThumbs = ids.compactMap {
                                URL(string: "https://img.youtube.com/vi/\($0)/hqdefault.jpg")
                            }
                        }
                    }
                }
            } catch {
                print("Failed to parse JSON: \(error)")
            }
        }.resume()
    }
    
    func fetchTimeToBeat(for id: Int) {
        let url = URL(string: "https://api.igdb.com/v4/game_time_to_beats")!
        var requestHeader = URLRequest(url: url)
        requestHeader.httpMethod = "POST"
        requestHeader.httpBody = """
            fields hastily, normally, completely, count;
            where game_id = \(id);
            limit 1;
        """.data(using: .utf8)

        requestHeader.setValue(Secrets.igdbClientID, forHTTPHeaderField: "Client-ID")
        requestHeader.setValue("Bearer \(Secrets.igdbAccessToken)", forHTTPHeaderField: "Authorization")
        requestHeader.setValue("application/json", forHTTPHeaderField: "Accept")

        URLSession.shared.dataTask(with: requestHeader) { [weak self] data, _, error in
            guard
                error == nil,
                let data,
                let rows = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
                let ttb  = rows.first
            else { return }

            // IGDB gives seconds → convert to hours for display
            func hrs(_ sec: Any?) -> Double {
                guard let s = sec as? Int else { return 0 }
                return Double(s) / 3600.0
            }

            DispatchQueue.main.async {
                self?.mainHours       = hrs(ttb["normally"])      // e.g. “Main: 18 h”
                self?.completionHours = hrs(ttb["completely"])    // e.g. “100 %: 42 h”
                self?.rushHours       = hrs(ttb["hastily"])       // optional “Rush: 14 h”
                self?.ttbVotes        = ttb["count"] as? Int ?? 0 // community sample size
            }
        }.resume()
    }

    
    /// Listens to feed or myPosts and keeps `posts` up-to-date for **this gameId**.
    @MainActor
    func startListening(choice: String, userId: String) {
        guard choice == "feed" || choice == "myPosts" else {
            print("❌ Invalid subcollection choice")
            return
        }

        // Clean up any previous listener
        listener?.remove()

        listener = db.collection("users")
            .document(userId)
            .collection(choice)
            .order(by: "createdDate", descending: true)
            .addSnapshotListener { [weak self] snap, error in
                guard let self else { return }

                if let error {
                    print("❌ \(choice) listener error:", error.localizedDescription)
                    return
                }

                let ids = snap?.documents.map { $0.documentID } ?? []

                Task { await self.updatePosts(from: ids) }
            }
    }

    /// Fetches `/posts/{id}` documents in chunks of ≤10 and filters by `gameId`.
    @MainActor
    private func updatePosts(from ids: [String]) async {
        self.postIds = ids                      // publish IDs immediately

        var fetched: [Post] = []

        for chunk in ids.chunked(into: 10) {
            do {
                let snap = try await db.collection("posts")
                    .whereField(FieldPath.documentID(), in: chunk)
                    .getDocuments()

                let posts = snap.documents.compactMap { try? $0.data(as: Post.self) }
                fetched += posts.filter { $0.gameId == self.gameId } // keep only this game
            } catch {
                print("⚠️ chunk fetch failed:", error)
            }
        }

        // Preserve feed order
        self.posts = fetched.sorted {
            ids.firstIndex(of: $0.id)! < ids.firstIndex(of: $1.id)!
        }
    }


    // Call this in deinit or when switching screens
    func stopListening() {
        listener?.remove()
        listener = nil
    }


}
