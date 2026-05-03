//
//  GameLibraryLesser.swift
//  NewMyths
//
//  Created by Aaron Berkness on 8/21/24.
//

import SwiftUI

struct GameLibraryLesser: View {
    
    var game: Int
    var gameName: String
    var gameCover: String
    var gameReleaseDate: String?
    

    var body: some View {
        HStack {
            if !gameCover.isEmpty {
                if let url = URL(string: gameCover.replacingOccurrences(of: "t_thumb", with: "t_cover_big")) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 90, height: 128)
//                            .padding(10)
                            .cornerRadius(5)
                    } placeholder: {
                        ProgressView() // Placeholder while the image loads
                            .frame(width: 90, height: 128)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(Color.gray, lineWidth: 1) // Set border color and width
                            )
//                            .padding(10)
                    }
                } else {
                    Text("Invalid URL")
                        .frame(width: 90, height: 128)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(5)
//                        .padding(10)
                }
            } else {
                Text("No image available")
                    .frame(width: 90, height: 128)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(5)
//                    .padding(10)
            }
                

            
            VStack(alignment: .leading) {
                Text(gameName)
                    .padding(.leading, 5)
                    .foregroundStyle(.primary)
                if let rawSecs = gameReleaseDate,           // unwrap the String
                   let secs    = Double(rawSecs) {          // String → Double
                       
                    let date = Date(timeIntervalSince1970: secs)   // Double → Date
                    
                    Text(date,
                         format: .dateTime.year().month().day())
                        .padding(.leading, 5)
                        .font(.caption2)
                        .foregroundStyle(.primary)

                } else {
                    Text("Release TBA")
                        .padding(.leading, 5)
                        .font(.caption2)
                        .foregroundStyle(.primary)
                }


            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    GameLibraryLesser(game: 1942, gameName: "The Witcher 3: Wild Hunt", gameCover: "https://images.igdb.com/igdb/image/upload/t_thumb/co670h.jpg")
}
