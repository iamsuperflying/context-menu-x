import SwiftUI

@main
struct ContextMenuXApp: App {
    @State private var storeManager = StoreManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(storeManager.templateStore)
                .environment(storeManager.bookmarkStore)
                .environment(storeManager.operationStore)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultPosition(.center)

        Settings {
            SettingsView()
                .environment(storeManager.templateStore)
                .environment(storeManager.bookmarkStore)
                .environment(storeManager.operationStore)
                .frame(minWidth: 640, minHeight: 480)
        }
    }
}

