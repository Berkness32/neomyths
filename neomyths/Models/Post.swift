//
//  Post.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/31/24.
//

import Foundation
import FirebaseFirestore

struct Post: Codable, Identifiable {
    var id: String   // ← now it’s filled automatically
    let userId: String
    let username: String//username
    let gameId: String //game
    let gameName: String //name
    let postType: String//postType
    let gameAttribute: String?//gameAttribute
    let thoughts: String//thoughts
    let createdDate: TimeInterval//date
    let gameCoverUrl: String//gameCoverUrl
    let imageUrl: String?//screenshotUrl
    let likeCount: Int?
}

extension Post {
    /// "Jan 4, 2025" – the format you were using in the old view
    var createdDateFormatted: String {
        Date(timeIntervalSince1970: createdDate)
            .formatted(date: .abbreviated, time: .omitted)
    }

    /// Cover → medium-size thumb, just like the `replacingOccurrences` call
    var coverMedURL: URL? {
        URL(string: gameCoverUrl.replacingOccurrences(of: "t_thumb",
                                                      with: "t_cover_med"))
    }
}
