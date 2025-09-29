import Foundation

public struct DirectoryBookmark: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var bookmarkData: Data

    public init(id: UUID = UUID(), name: String, bookmarkData: Data) {
        self.id = id
        self.name = name
        self.bookmarkData = bookmarkData
    }
}

