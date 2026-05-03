//
//  RootView.swift
//  NewMyths
//
//  Created by Aaron Berkness on 5/12/25.
//
import SwiftUI
import SwiftData
import FirebaseFirestore

struct RootView: View {
    private let userId: String
    @StateObject private var viewModel = MainViewModel()

    init(userId: String) {
        self.userId = userId
    }

    var body: some View {
        // 1️⃣ Create each SwiftUI view hosted in UIHostingController, then embed in UINavigationController
        // Home
        let homeHost = UIHostingController(
            rootView: HomePage(userId: userId)
                .environmentObject(viewModel)
        )
        let homeNav = UINavigationController(rootViewController: homeHost)
        homeNav.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(systemName: "house"),
            tag: 0
        )
        homeNav.navigationBar.isHidden = true

        // Search
        let searchHost = UIHostingController(
            rootView: GameSearch(userId: userId)
                .environmentObject(viewModel)
        )
        let searchNav = UINavigationController(rootViewController: searchHost)
        searchNav.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(systemName: "magnifyingglass"),
            tag: 1
        )
        searchNav.navigationBar.isHidden = true

        // New Post
        let postHost = UIHostingController(
            rootView: newPost(userId: userId)
                .environmentObject(viewModel)
        )
        let postNav = UINavigationController(rootViewController: postHost)
        postNav.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(systemName: "plus"),
            tag: 2
        )
        postNav.navigationBar.isHidden = true

        // Library
        let libraryHost = UIHostingController(
            rootView: GameLibraryView(userId: userId)
                .environmentObject(viewModel)
        )
        let libraryNav = UINavigationController(rootViewController: libraryHost)
        libraryNav.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(systemName: "books.vertical"),
            tag: 3
        )
        libraryNav.navigationBar.isHidden = true

        // Profile
        let profileHost = UIHostingController(
            rootView: ProfileView(userId: userId, tabIndex: 4)
                .environmentObject(viewModel)
        )
        let profileNav = UINavigationController(rootViewController: profileHost)
        profileNav.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(systemName: "person"),
            tag: 4
        )
        profileNav.navigationBar.isHidden = true

        // 2️⃣ Inject them into CustomTabView
        return CustomTabView(
            viewControllers: [homeNav, searchNav, postNav, libraryNav, profileNav],
            selectedIndex: $viewModel.selectedIndex
        )
        .edgesIgnoringSafeArea(.all)
    }
}


#Preview {

    return RootView(userId: "preview-user-id")
    
}
