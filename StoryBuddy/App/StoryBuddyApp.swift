//
//  StoryBuddyApp.swift
//  StoryBuddy
//
//  Main app entry point
//

import SwiftUI

@main
struct StoryBuddyApp: App {
    @StateObject private var storyViewModel = StoryViewModel()

    init() {
        // Configure app appearance
        configureAppearance()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(storyViewModel)
                .onAppear {
                    // Configure AI services
                    // In production, load these from secure storage or config
                    let openAIKey = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
                    let imageAPIKey = ProcessInfo.processInfo.environment["IMAGE_API_KEY"] ?? ""

                    if !openAIKey.isEmpty {
                        storyViewModel.configure(
                            openAIKey: openAIKey,
                            imageAPIKey: imageAPIKey,
                            imageProvider: .dalle
                        )
                    }
                }
        }
    }

    private func configureAppearance() {
        // Configure navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        appearance.titleTextAttributes = [.foregroundColor: UIColor.label]

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
}
