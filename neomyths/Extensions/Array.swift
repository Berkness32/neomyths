//
//  Array.swift
//  NewMyths
//
//  Created by Aaron Berkness on 6/5/25.
//

//  Array+Chunked.swift
//  Created by … on …

import Foundation

extension Array {
    /// Splits the array into chunks of the given size.
    /// Example: `[1,2,3,4,5].chunked(into: 2)` → `[[1,2], [3,4], [5]]`
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [] }
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0 ..< Swift.min($0 + size, count)])
        }
    }
}
