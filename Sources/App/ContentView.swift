import SwiftUI

struct ContentView: View {
    @State private var initialized = false

    var body: some View {
        NavigationSplitView {
            SidebarView()
        } detail: {
            TemplatesView()
        }
        .task {
            guard !initialized else { return }
            StoreManager.shared.loadAllStores()
            initialized = true
        }
    }
}

private struct SidebarView: View {
    var body: some View {
        List {
            NavigationLink(destination: TemplatesView()) {
                Label("新建文件模板", systemImage: "doc.badge.plus")
            }
            NavigationLink(destination: DestinationsView()) {
                Label("快捷移动与复制", systemImage: "folder.badge.arrowtriangle.forward")
            }
            NavigationLink(destination: FavoritesView()) {
                Label("常用目录", systemImage: "star.circle")
            }
        }
        .listStyle(.sidebar)
    }
}

