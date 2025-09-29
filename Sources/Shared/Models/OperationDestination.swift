import Foundation

public struct OperationDestination: Identifiable, Hashable, Codable, Sendable {
    public enum Kind: String, Codable, Sendable {
        case copy
        case move
    }

    public let id: UUID
    public var name: String
    public var bookmark: DirectoryBookmark
    public var kind: Kind

    public init(id: UUID = UUID(), name: String, bookmark: DirectoryBookmark, kind: Kind) {
        self.id = id
        self.name = name
        self.bookmark = bookmark
        self.kind = kind
    }
}

