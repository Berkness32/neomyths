//
//  Colors.swift
//  ReviewsJournal-Storage
//
//  Created by Aaron Berkness on 8/7/24.
//

import Foundation
import SwiftUI

extension Color {
    // Light Mode Colors:
    
    // Light mode background - light beige
    public static let lightBackground = Color(red: 0.98, green: 0.89, blue: 0.81)
    
    
    // Light mode button - deep red
    public static let lightButton = Color(red: 0.59, green: 0.18, blue: 0.14)
    
    /* Light mode textbox - super light beige (borderline white)
    public static let lightTextbox = Color(red: 0.93, green: 0.78, blue: 0.65) */
    public static let lightTextbox = Color(red: 0.98, green: 0.95, blue: 0.92)
    
    // --------------------------------------------------------------------------------
    
    // Dark Mode Colors:
    public static let darkBackground = Color(red: 0.1, green: 0.13, blue: 0.13)
    
    public static let darkText = Color(red: 0.73, green: 0.77, blue: 0.80)
    
    public static let darkTextbox = Color(red: 0.05, green: 0.05, blue: 0.19)
    
    // Darker accent
    public static let darkAccent = Color(red: 0.04, green: 0.31, blue: 0.42)
    
    // Lighter Accent 199, 234, 249
    public static let darkAccent2 = Color(red: 0.78, green: 0.92, blue: 0.98)
    
    // Lighter Accent (periwinkle - purple) 194, 194, 255
    public static let darkAccent3 = Color(red: 0.76, green: 0.76, blue: 1)
    
}
