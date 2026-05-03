//
//  TabFunction.swift
//  NewMyths
//
//  Created by Aaron Berkness on 5/12/25.
//

import SwiftUI

extension Notification.Name {
  /// Posted by your Coordinator when the user taps the same tab twice.
  static let tabReselected = Notification.Name("tabReselected")
}


struct CustomTabView: UIViewControllerRepresentable {
    let viewControllers: [UIViewController]
    @Binding var selectedIndex: Int
    
    func makeUIViewController(context: Context) -> UITabBarController {
        print("Making UI View Controller")

        let tab = UITabBarController()
        tab.viewControllers = viewControllers
        tab.delegate = context.coordinator
        return tab
    }
    
    func updateUIViewController(_ uiVC: UITabBarController, context: Context) {
        uiVC.selectedIndex = selectedIndex
        
        print("Updating UI View Controller")
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITabBarControllerDelegate {
        var parent: CustomTabView
        private var lastIndex = 0
        
        init(_ parent: CustomTabView) {
            self.parent = parent
            self.lastIndex = parent.selectedIndex
        }
        
        func tabBarController(_ tabBarController: UITabBarController,
                              didSelect viewController: UIViewController) {
            let idx = tabBarController.selectedIndex
            
            print("Selected index is \(idx)")
            
            if idx == lastIndex {
                // user tapped the same tab a second time!
                if let nav = viewController as? UINavigationController {
                    print("Popping to root")
                    nav.popToRootViewController(animated: true)
                }
                
                print("📣 Posting .tabReselected for index \(idx)")
                NotificationCenter.default.post(
                  name: .tabReselected,
                  object: idx     // pass the tab index as the `object`
                )
            }
            lastIndex = idx
            print("Updated Last index is \(lastIndex)")
            parent.selectedIndex = idx
            print("Updated Selected index is \(idx)")
        }
    }
}
