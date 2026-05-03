//
//  LoginView.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/29/24.
//

import SwiftUI

struct LoginView: View {
    
    @StateObject var viewModel = LoginViewModel()
    
    var body: some View {
        NavigationStack {
            // Header
            VStack {
                Text("NeoMyths")
                    .font(.title)
                
                
                Spacer()
                
                if !viewModel.errorMessage.isEmpty {
                    Text(viewModel.errorMessage)
                        .foregroundStyle(Color.red)
                }
                
                Form {
                    TextField("Email Address", text: $viewModel.email)
                        .textInputAutocapitalization(.none)
                        .autocorrectionDisabled()
                    SecureField("Password", text: $viewModel.password)
                    
                    Button {
                        viewModel.login()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .foregroundStyle(Color.darkTextbox)
                            Text("Log In")
                                .foregroundStyle(Color.darkText)
                                .bold()
                        }
                    }
                    .padding(10)
                    
                }
                .frame(height: 250)

                // Google Sign-In Button
                Button(action: {
                    if let rootVC = UIApplication.shared.rootViewController {
                        viewModel.loginWithGoogle(presenting: rootVC)
                    } else {
                        viewModel.errorMessage = "Unable to access root view controller"
                    }
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .foregroundStyle(Color.blue)
                        Text("Sign in with Google")
                            .foregroundStyle(Color.white)
                            .bold()
                    }
                }
                .padding(10)
                .frame(width: 325, height: 55)

                
                Spacer()
                
                // Create account
                Text("New around here?")
                NavigationLink("Create Account",
                               destination: RegisterView())
            }
            .padding(.bottom, 30)
        }
    }
}

#Preview {
    LoginView()
}
