//
//  FullScreenImageViewer.swift
//  NewMyths
//
//  Created by Aaron Berkness on 6/11/25.
//
import SwiftUI

import SwiftUI

struct FullScreenImageViewer: View {
    let imageURL: URL           // this can be the high-res url you promote to

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Low-res (or same) as instant background (optional, if you pass both)
            // AsyncImage(url: lowResURL) { phase in ... }

            // High-res loader with a soft fade-in
            AsyncImage(url: imageURL, transaction: Transaction(animation: .easeInOut)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .transition(.opacity)
                        .onTapGesture { dismiss() }
                case .empty:
                    ProgressView()
                        .scaleEffect(1.2)
                        .tint(.white)
                case .failure(_):
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.gray)
                        .onTapGesture { dismiss() }
                @unknown default:
                    EmptyView()
                }
            }
            .padding() // small inset so the close button doesn't overlap the image edge

            // Close button
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundStyle(.white)
                            .shadow(radius: 3)
                            .padding(8)                     // big tap target
                    }
                    .accessibilityLabel("Close")
                }
                Spacer()
            }
            .padding(.top, 8)
            .padding(.trailing, 8)
        }
        .statusBarHidden() // optional
    }
}

#Preview {
    FullScreenImageViewer(imageURL: URL(string: "https://images.igdb.com/igdb/image/upload/t_thumb/co45xc.jpg")!)
}
