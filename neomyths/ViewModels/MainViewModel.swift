//
//  MainViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/29/24.
//

import FirebaseAuth
import Foundation


class MainViewModel: ObservableObject {
    @Published var currentUserId: String = ""
    private var handler: AuthStateDidChangeListenerHandle?
    @Published var selectedIndex: Int = 0

    
    init() {
        self.handler = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                self?.currentUserId = user?.uid ?? ""
            }
        }
    }
    
    public var isSignedIn: Bool {
        return Auth.auth().currentUser != nil
    }
}
