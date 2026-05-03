//
//  RegisterViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 8/14/24.
//

import FirebaseFirestore
import FirebaseCore
import FirebaseAuth
import GoogleSignIn
import Foundation


class RegisterViewModel: ObservableObject {
    @Published var name = ""
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var errorMessage = " "
    
    @Published var username = ""
    @Published var avatar = ""

    init() { }
    
    func register() {
        guard validate() else {
            return
        }
        
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            guard let userId = result?.user.uid else {
                return
            }
            
            self?.insertUserRecord(id: userId)
        }
    }
    
    private func insertUserRecord(id: String) {
        let newUser = User(id: id,
                           username: username,
                           name: name,
                           email: email,
                           joined: Date().timeIntervalSince1970)
        
                                    
        
        let db = Firestore.firestore()
        db.collection("users")
            .document(id)
            .setData(newUser.asDictionary())
        
    }
    
    private func validate() -> Bool {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
              !email.trimmingCharacters(in: .whitespaces).isEmpty,
              !password.trimmingCharacters(in: .whitespaces).isEmpty
        else {
            return false
        }
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            return false
        }
        
        guard email.contains("@") && email.contains(".") else {
            return false
        }
        
        guard password.count >= 6 else {
            return false
        }
        
        return true
    }
    
    func loginWithGoogle(presenting: UIViewController, username: String) {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            errorMessage = "Failed to retrieve client ID"
            return
        }

        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        GIDSignIn.sharedInstance.signIn(withPresenting: presenting) { [unowned self] result, error in
            if let error = error {
                self.errorMessage = "Google sign-in failed: \(error.localizedDescription)"
                return
            }

            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                self.errorMessage = "Google sign-in failed: No user or token"
                return
            }

            let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: user.accessToken.tokenString)

            Auth.auth().signIn(with: credential) { authResult, error in
                if let error = error {
                    self.errorMessage = "Firebase login with Google failed: \(error.localizedDescription)"
                    return
                }

                guard let userId = authResult?.user.uid else { return }

                self.checkAndInsertUserRecord(id: userId, username: username, name: user.profile?.name ?? "", email: user.profile?.email ?? "")
            }
        }
    }

    private func checkAndInsertUserRecord(id: String, username: String, name: String, email: String) {
        let db = Firestore.firestore()
        let userDoc = db.collection("users").document(id)
        let usernameDoc = db.collection("usernames").document(id)

        userDoc.getDocument { document, error in
            if let document = document, document.exists {
                // User already exists, no need to insert
            } else {
                // User does not exist, insert new record
                let newUser = User(id: id, username: username, name: name, email: email, joined: Date().timeIntervalSince1970)
                userDoc.setData(newUser.asDictionary())
            }
        }
        
        usernameDoc.getDocument { document, error in
            if let document = document, document.exists {
                // User already exists, no need to insert
            } else {
                // User does not exist, insert new record
                let newUsername = Username(id: id, username: username)
                userDoc.setData(newUsername.asDictionary())
            }
        }
    }
    
    
    
    
    
    
    
}
