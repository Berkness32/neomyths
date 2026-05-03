//
//  addToLibrary.swift
//  NewMyths
//
//  Created by Aaron Berkness on 11/13/24.
//

import SwiftUI

struct addToLibrary: View {
    @Binding var showAlert: Bool
    
    var body: some View {
            VStack(spacing: 20) {
                Text("Add to Library")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("Do you want to add this game to your library?")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                

                Button(action: {
//                    addToLibrary()
                    showAlert = false
                }) {
                    HStack {
                        Text("Currently Playing")
                        Spacer()
                        Image(systemName: "plus.circle")
                    }
                }
                
                Divider()

                Button(action: {
//                    addToLibrary()
                    showAlert = false
                }) {
                    HStack {
                        Text("Finished")
                        Spacer()
                        Image(systemName: "plus.circle")
                    }
                }
                
                Divider()

                Button(action: {
//                    addToLibrary()
                    showAlert = false
                }) {
                    HStack {
                        Text("Next Up")
                        Spacer()
                        Image(systemName: "plus.circle")
                    }
                }
                .padding(.bottom, 10)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(15)
            .shadow(radius: 10)
            .frame(maxWidth: 300)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.black.opacity(0.2), lineWidth: 1)
            )
    }
}

#Preview {
    addToLibrary(showAlert: .constant(true))
}
