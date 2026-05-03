//
//  GameLibraryViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 11/13/24.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

class GameLibraryViewModel: ObservableObject {
    
    init() { }
    
    func delete(id: String, library: String) {
        // Get current user id
        guard let uId = Auth.auth().currentUser?.uid else {
            return
        }
        
        let db = Firestore.firestore()
        
        db.collection("users")
            .document(uId)
            .collection(library)
            .document(id)
            .delete()
    }
}
