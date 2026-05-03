//
//  RegisterView.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/29/24.
//

import SwiftUI

struct RegisterView: View {
    
    @StateObject var viewModel = RegisterViewModel()
    @State var googleRegister = false
    @State var validGoogleUsername = false
    
    var body: some View {
        VStack {
            Text("NeoMyths")
                .font(.title)
                .padding(.bottom, 30)
            
            
            
            if !viewModel.errorMessage.isEmpty {
                Text(viewModel.errorMessage)
                    .foregroundStyle(Color.red)
            }
            
            if googleRegister == false {
                Form {
                    
                    TextField("Full Name", text: $viewModel.name)
                        .autocorrectionDisabled()
                    TextField("Email Address", text: $viewModel.email)
                        .textInputAutocapitalization(.none)
                        .autocorrectionDisabled()
                    
                    // Need to check whether anyone else has this username
                    TextField("Username", text: $viewModel.username)
                        .textInputAutocapitalization(.none)
                        .autocorrectionDisabled()
                    SecureField("Password", text: $viewModel.password)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.none)
                    SecureField("Confirm Password", text: $viewModel.confirmPassword)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.none)
                    
                    Button {
                        viewModel.register()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .foregroundStyle(Color.darkTextbox)
                            Text("Create Account")
                                .foregroundStyle(Color.darkText)
                                .bold()
                        }
                    }
                    .padding(10)
                }
                .frame(height: 350)
            } else if googleRegister == true {
                
                VStack {
                    
                    
                    // Not greate styling yet
                    HStack {
                        Spacer()
                        Button(action: {
                            withAnimation(.spring) {
                                googleRegister = false
                            }
                        }) {
                            Image(systemName: "xmark")
                        }
                        .padding(.top, 10)
                        .padding(.trailing, 10)
                    }
                    
                    VStack {
                        // Need to check whether anyone else has this username
                        // if valid then validGoogleUsername = true
                        TextField("Username", text: $viewModel.username)
                            .textInputAutocapitalization(.none)
                            .autocorrectionDisabled()
                            .padding(.top, 10)
                            .padding(.horizontal, 15)

                        
                        Divider()
                            .padding(.bottom, 10)
                            .padding(.horizontal, 15)
                    }
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .frame(width: 360, height: 150)
                    
                    // Google Sign-In Button
                    Button(action: {
                        if let rootVC = UIApplication.shared.rootViewController {
                            // Nothing in place yet to make validGoogleUsername true
                            if validGoogleUsername == true {
                                viewModel.loginWithGoogle(presenting: rootVC, username: viewModel.username)
                            } else {
                                viewModel.errorMessage = "Please enter a valid username"
                            }
                        } else {
                            viewModel.errorMessage = "Unable to access root view controller"
                        }
                    }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .foregroundStyle(Color.blue)
                            Text("Next")
                                .foregroundStyle(Color.white)
                                .bold()
                        }
                    }
                    .padding(10)
                    .frame(width: 325, height: 55)
                }
                .background(Color.gray.opacity(0.2))

            }

            // Google Sign-In Button
            if googleRegister == false {
                Button(action: {
                    withAnimation(.spring) {
                        googleRegister = true
                    }
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .foregroundStyle(Color.blue)
                        Text("Register with Google")
                            .foregroundStyle(Color.white)
                            .bold()
                    }
                }
                .padding(10)
                .frame(width: 325, height: 55)
            }
            
            Spacer()
        }
    }
}

#Preview {
    RegisterView()
}
