//
//  LoginViewModel.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/29/24.
//

import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import GoogleSignIn
import Foundation

class LoginViewModel: ObservableObject {
    
    @Published var email = ""
    @Published var username = ""
    @Published var password = ""
    @Published var errorMessage = " "
    
    init() {}
    
    func login() {
        guard validate() else {
            return
        }
        
        // Try to log in
        Auth.auth().signIn(withEmail: email, password: password)
    }
    
    func validate() -> Bool {
        errorMessage = "" // Reset the error message
        
        guard !email.trimmingCharacters(in: .whitespaces).isEmpty,
              !password.trimmingCharacters(in: .whitespaces).isEmpty else {
            
            errorMessage = "Please fill in all fields"
            return false
        }
        
        guard email.contains("@") && email.contains(".") else {
            
            errorMessage = "Please enter valid email."
            return false
        }
        
        return true
    }
    
    func loginWithGoogle(presenting: UIViewController) {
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

                guard let userId = authResult?.user.uid else {
                    self.errorMessage = "Unable to retrieve user ID after login."
                    return
                }

                // 🔍 Check if user document exists
                let db = Firestore.firestore()
                let userDocRef = db.collection("users").document(userId)

                userDocRef.getDocument { document, error in
                    if let error = error {
                        self.errorMessage = "Error checking user record: \(error.localizedDescription)"
                        return
                    }

                    if let document = document, document.exists {
                        // ✅ User exists, proceed as normal
                        print("User exists. Proceeding to app.")
                    } else {
                        // ❌ User doesn't exist — treat as login failure
                        self.errorMessage = "Account does not exist. Please register before logging in."
                        // Optionally sign out immediately
                        do {
                            try Auth.auth().signOut()
                        } catch {
                            print("Error signing out: \(error.localizedDescription)")
                        }
                    }
                }
            }
        }
    }


//    private func checkAndInsertUserRecord(id: String, username: String, name: String, email: String) {
//        let db = Firestore.firestore()
//        let userDoc = db.collection("users").document(id)
//
//        userDoc.getDocument { document, error in
//            if let document = document, document.exists {
//                // User already exists, no need to insert
//            } else {
//                // User does not exist, insert new record
//                let newUser = User(id: id, username: username, name: name, email: email, joined: Date().timeIntervalSince1970)
//                userDoc.setData(newUser.asDictionary())
//            }
//        }
//    }
//    
    
    
    
    
    
}
