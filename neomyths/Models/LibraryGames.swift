//
//  LibraryGames.swift
//  NewMyths
//
//  Created by Aaron Berkness on 11/13/24.
//

import Foundation

struct LibraryGames: Codable, Identifiable {
    let id: String
    let title: String
    let imageUrl: String // Optional to handle posts without images
    let gameReleaseDate: String?       // <-- optional

    var releaseEpoch: Int? {
        gameReleaseDate.flatMap { Int($0) }
    }
}
