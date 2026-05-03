//
//  User.swift
//  NewMyths
//
//  Created by Aaron Berkness on 8/14/24.
//

import Foundation

struct User: Codable, Identifiable {
    let id: String
    let username: String
    let name: String
    let email: String
    let joined: TimeInterval
}
