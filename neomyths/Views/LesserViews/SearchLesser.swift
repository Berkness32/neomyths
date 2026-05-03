//
//  SearchLesser.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/22/24.
//

import SwiftUI

struct SearchLesser: View {
    var game: Int
    var gameName: String
    var gameCover: String
    var gameReleaseDate: Int?
    
    var body: some View {
        HStack {
            if !gameCover.isEmpty {
                if let url = URL(string: gameCover.replacingOccurrences(of: "t_thumb", with: "t_cover_big")) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 90, height: 128)
                            .cornerRadius(5)
                    } placeholder: {
                        ProgressView() // Placeholder while the image loads
                            .frame(width: 90, height: 128)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(Color.gray, lineWidth: 1) // Set border color and width
                            )
                    }
                } else {
                    Text("Invalid URL")
                }
            } else {
                Text("No image available")
            }
            VStack(alignment: .leading) {
                Text(gameName)
                if let secs = gameReleaseDate {               // unwrap the Int
                    let date = Date(timeIntervalSince1970:    // convert to Date
                                     TimeInterval(secs))
                    
                    Text(date,                                // give Text a Date
                         format: .dateTime.year().month().day())
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Release TBA")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

            }
        }
        
    }
    
}

#Preview {
    SearchLesser(game: 1942, gameName: "The Witcher 3: Wild Hunt", gameCover: "https://images.igdb.com/igdb/image/upload/t_thumb/co670h.jpg", gameReleaseDate: 1005782400)
}
