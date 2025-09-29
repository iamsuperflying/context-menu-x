import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            TemplatesView()
                .tabItem {
                    Label("模板", systemImage: "doc.badge.plus")
                }

            DestinationsView()
                .tabItem {
                    Label("移动复制", systemImage: "folder.badge.plus")
                }

            FavoritesView()
                .tabItem {
                    Label("常用目录", systemImage: "star")
                }
        }
        .tabViewStyle(.automatic)
        .padding()
    }
}

