//
//  Extensions.swift
//  NewMyths
//
//  Created by Aaron Berkness on 10/29/24.
//

import Foundation
import UIKit

extension Encodable {
    func asDictionary() -> [String: Any] {
        guard let data = try? JSONEncoder().encode(self) else {
            return [:]
        }
        
        do {
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            return json ?? [:]
        } catch {
            return [:]
        }
    }
}

extension URL: Identifiable {
    public var id: String { absoluteString }   // lets URL satisfy Identifiable
}


extension UIApplication {
    var rootViewController: UIViewController? {
        guard let scene = connectedScenes.first as? UIWindowScene else { return nil }
        return scene.windows.first?.rootViewController
    }
}
