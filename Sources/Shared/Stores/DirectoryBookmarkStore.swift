import Foundation

@Observable
@MainActor
public final class DirectoryBookmarkStore {
    private let url: URL
    public private(set) var bookmarks: [DirectoryBookmark] = []

    public init(filename: String = "bookmarks.json") {
        self.url = SharedContainer.storageURL(filename: filename)
    }

    public func all() -> [DirectoryBookmark] {
        bookmarks
    }

    public func load() {
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let decoded = try decoder.decode([DirectoryBookmark].self, from: data)
            bookmarks = decoded
        } catch {
            bookmarks = []
        }
    }

    public func upsert(_ bookmark: DirectoryBookmark) {
        var updated = bookmarks
        if let index = updated.firstIndex(where: { $0.id == bookmark.id }) {
            updated[index] = bookmark
        } else {
            updated.append(bookmark)
        }
        bookmarks = updated
        save(bookmarks: updated)
    }

    public func delete(_ bookmark: DirectoryBookmark) {
        let updated = bookmarks.filter { $0.id != bookmark.id }
        bookmarks = updated
        save(bookmarks: updated)
    }

    private func save(bookmarks: [DirectoryBookmark]) {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes]
            let data = try encoder.encode(bookmarks)
            try data.write(to: url, options: .atomic)
        } catch {
            print("Failed to save bookmarks: \(error)")
        }
    }
}

