//
//  FormattingFunctions.swift
//  ReviewsJournal-Storage
//
//  Created by Aaron Berkness on 8/7/24.
//

import Foundation

func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .none
    return formatter.string(from: date)
}
