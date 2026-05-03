//
//  myPost.swift
//  NewMyths
//
//  Created by Aaron Berkness on 5/15/25.
//

import Foundation

struct MyPost: Codable, Identifiable {
    let id: String
    let createdDate: TimeInterval
}
