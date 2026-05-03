//
//  GameSearchViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 11/17/24.
//

import Foundation
import FirebaseFirestore

class GameSearchViewModel: ObservableObject {
    
    @Published var gameIDs: [Int] = []
    @Published var gameNames: [String] = []
    @Published var gameImages: [String] = []
    @Published var gameReleaseDates: [Int] = []
    
    @Published var matchedUsers: [Username] = []
    
    func searchGame(name: String) {
        let url = URL(string: "https://api.igdb.com/v4/games")!
        var requestHeader = URLRequest(url: url)
        let query = """
        fields id, name, cover.url, first_release_date;
        search "\(name)";
        limit 10;
        """


        requestHeader.httpBody = query.data(using: .utf8)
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
                    if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
                        
                        DispatchQueue.main.async {
                            
                            // Clear the previous results
                            self?.gameIDs = []
                            self?.gameNames = []
                            self?.gameImages = []
                            self?.gameReleaseDates = []
                            
                            
                            // Extract game IDs and add them to the array
                            for game in json {
                                
                                if let id = game["id"] as? Int,
                                   let name = game["name"] as? String,
                                   let release = game["first_release_date"] as? Int {
                                    
                                    let coverURL: String
                                    if let cover = (game["cover"] as? [String: Any])?["url"] as? String {
                                        coverURL = "https:\(cover)" // Full cover URL
                                    } else {
                                        coverURL = "No Cover" // Placeholder
                                    }
                                    
                                    
                                    // Append individual data to arrays
                                    self?.gameIDs.append(id)
                                    self?.gameNames.append(name)
                                    self?.gameImages.append(coverURL)
                                    self?.gameReleaseDates.append(release)
                                }
                            }
                            
                            
                            print("Game Release Dates: \(self?.gameReleaseDates ?? [])")
                        }
                    }
                } catch {
                    print("Failed to parse JSON: \(error)")
                }
            }.resume()
    }
    

    func searchUsers(inputText: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard !inputText.isEmpty else {
            DispatchQueue.main.async {
                self.matchedUsers = []
            }
            completion(.success(()))
            return
        }

        let db = Firestore.firestore()
        let searchText = inputText.lowercased()
        let queryLimit = 10

        db.collection("usernames")
            .whereField("username", isGreaterThanOrEqualTo: searchText)
            .whereField("username", isLessThanOrEqualTo: searchText + "\u{f8ff}")
            .limit(to: queryLimit)
            .getDocuments { (querySnapshot, error) in
                if let error = error {
                    print("Firestore query failed: \(error.localizedDescription)")
                    completion(.failure(error))
                    return
                }

                guard let documents = querySnapshot?.documents, !documents.isEmpty else {
                    print("No matching documents found for search text: \(searchText)")
                    DispatchQueue.main.async {
                        self.matchedUsers = []
                    }
                    completion(.failure(NSError(
                        domain: "UserSearch",
                        code: 404,
                        userInfo: [NSLocalizedDescriptionKey: "No matching users found"]
                    )))
                    return
                }

                let users: [Username] = documents.compactMap { doc in
                    // Manually decode to inject the Firestore document ID as `id`
                    var data = doc.data()
                    data["id"] = doc.documentID
                    do {
                        let jsonData = try JSONSerialization.data(withJSONObject: data, options: [])
                        return try JSONDecoder().decode(Username.self, from: jsonData)
                    } catch {
                        print("Failed to decode Username: \(error)")
                        return nil
                    }
                }

                DispatchQueue.main.async {
                    self.matchedUsers = users
                }
                completion(.success(()))
            }
    }



}
