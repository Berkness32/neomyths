//
//  PostsViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 6/16/25.
//
import SwiftUI
import FirebaseAuth

class PostsViewModel: ObservableObject {
    
    init() { }

    func isCurrentUser(_ userId: String) -> Bool {
        Auth.auth().currentUser?.uid == userId
    }
}
