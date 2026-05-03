//
//  Item.swift
//  NewMyths
//
//  Created by Aaron Berkness on 8/11/24.
//

import Foundation
import SwiftData

@Model
final class Review {
    var gameId: Int
    var timestamp: Date
    var score: Int
    var thoughts: String
    
    init(gameId: Int, timestamp: Date, score: Int, thoughts: String) {
        self.gameId = gameId
        self.timestamp = timestamp
        self.score = score
        self.thoughts = thoughts
    }
}
