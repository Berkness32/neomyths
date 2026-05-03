//
//  FavoriteGame.swift
//  NewMyths
//
//  Created by Aaron Berkness on 6/18/25.
//

import SwiftUI

struct FavoriteGame: View {
    /// Thumbnail URL *as text* (may be empty or invalid)
    let thumbURL: String

    /// Convert `t_thumb` → `t_cover_big` and build a real URL
    private var largeCoverURL: URL? {
        guard !thumbURL.isEmpty else { return nil }
        return URL(
            string: thumbURL.replacingOccurrences(of: "t_thumb",
                                                  with: "t_cover_big")
        )
    }

    var body: some View {
        Group {
            if let url = largeCoverURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure(_):
                        placeholder(text: "Invalid image")
                    default:            // .empty or .progress
                        ProgressView()
                    }
                }
            } else {
                placeholder(text: "No image")
            }
        }
        .frame(width: 90, height: 128)
        .clipShape(RoundedRectangle(cornerRadius: 5))
        .overlay(                               // thin grey border
            RoundedRectangle(cornerRadius: 5)
                .stroke(Color.gray.opacity(0.6), lineWidth: 1)
        )
        .padding(5)
    }

    // Simple placeholder so we don’t repeat the same modifiers
    @ViewBuilder
    private func placeholder(text: String) -> some View {
        Text(text)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.gray.opacity(0.2))
    }
    
}
