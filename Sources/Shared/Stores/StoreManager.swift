import Foundation

@MainActor
public final class StoreManager {
    public static let shared = StoreManager()

    public let templateStore = TemplateStore()
    public let bookmarkStore = DirectoryBookmarkStore()
    public let operationStore = OperationDestinationStore()

    private init() {}

    public func loadAllStores() {
        templateStore.loadDefaultsIfNeeded()
        bookmarkStore.load()
        operationStore.load()
    }
}
