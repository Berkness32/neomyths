//
//  Comment.swift
//  NewMyths
//
//  Created by Aaron Berkness on 6/23/25.
//

import Foundation
import FirebaseFirestore

// MARK: - Comment DTO
struct Comment: Identifiable, Codable {
    @DocumentID var id: String?
    let uid       : String
    let username  : String
    let body      : String
    let timestamp : Timestamp
    
    // Firestore requires an empty ctor for decoding
    init() {
        self.id        = nil
        self.uid       = ""
        self.username  = ""
        self.body      = ""
        self.timestamp = .init(date: .distantPast)
    }
    
    init(uid: String, username: String, body: String) {
        self.uid       = uid
        self.username  = username
        self.body      = body
        self.timestamp = Timestamp(date: .now)
    }
}

