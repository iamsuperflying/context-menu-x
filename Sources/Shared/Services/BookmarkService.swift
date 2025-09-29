import AppKit
import Foundation

public enum BookmarkServiceError: Error {
    case userCancelled
    case bookmarkCreationFailed
}

public actor BookmarkService {
    public init() {}

    public func requestDirectoryBookmark(prompt: String) async throws -> DirectoryBookmark {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.main.async {
                let panel = NSOpenPanel()
                panel.message = prompt
                panel.prompt = "选择"
                panel.canChooseDirectories = true
                panel.canChooseFiles = false
                panel.allowsMultipleSelection = false
                panel.begin { response in
                    guard response == .OK, let url = panel.url else {
                        continuation.resume(throwing: BookmarkServiceError.userCancelled)
                        return
                    }
                    do {
                        let bookmarkData = try url.bookmarkData(
                            options: [.withSecurityScope],
                            includingResourceValuesForKeys: nil,
                            relativeTo: nil
                        )
                        let bookmark = DirectoryBookmark(name: url.lastPathComponent, bookmarkData: bookmarkData)
                        continuation.resume(returning: bookmark)
                    } catch {
                        continuation.resume(throwing: BookmarkServiceError.bookmarkCreationFailed)
                    }
                }
            }
        }
    }

    public nonisolated func resolveURL(from bookmark: DirectoryBookmark) throws -> URL {
        var isStale = false
        let url = try URL(resolvingBookmarkData: bookmark.bookmarkData, options: [.withSecurityScope], relativeTo: nil, bookmarkDataIsStale: &isStale)
        if isStale {
            let newData = try url.bookmarkData(
                options: [.withSecurityScope],
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            )
            return url
        }
        return url
    }

    public func accessURL<R>(from bookmark: DirectoryBookmark, perform: (URL) throws -> R) throws -> R {
        let url = try resolveURL(from: bookmark)
        guard url.startAccessingSecurityScopedResource() else {
            throw BookmarkServiceError.bookmarkCreationFailed
        }
        defer { url.stopAccessingSecurityScopedResource() }
        return try perform(url)
    }
}

