import Foundation

public struct FileTemplate: Identifiable, Hashable, Codable, Sendable {
    public struct BundleSource: Hashable, Codable, Sendable {
        public let resourceName: String
        public let fileExtension: String

        public init(resourceName: String, fileExtension: String) {
            self.resourceName = resourceName
            self.fileExtension = fileExtension
        }
    }

    public enum Source: Hashable, Codable, Sendable {
        case bundle(BundleSource)
        case userDefined(relativePath: String)

        private enum CodingKeys: String, CodingKey {
            case type
            case resourceName
            case fileExtension
            case relativePath
        }

        private enum Kind: String, Codable, Sendable {
            case bundle
            case userDefined
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let kind = try container.decode(Kind.self, forKey: .type)
            switch kind {
            case .bundle:
                let resourceName = try container.decode(String.self, forKey: .resourceName)
                let fileExtension = try container.decode(String.self, forKey: .fileExtension)
                self = .bundle(.init(resourceName: resourceName, fileExtension: fileExtension))
            case .userDefined:
                let relativePath = try container.decode(String.self, forKey: .relativePath)
                self = .userDefined(relativePath: relativePath)
            }
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            switch self {
            case let .bundle(bundleSource):
                try container.encode(Kind.bundle, forKey: .type)
                try container.encode(bundleSource.resourceName, forKey: .resourceName)
                try container.encode(bundleSource.fileExtension, forKey: .fileExtension)
            case let .userDefined(relativePath):
                try container.encode(Kind.userDefined, forKey: .type)
                try container.encode(relativePath, forKey: .relativePath)
            }
        }
    }

    public enum ContentStrategy: Hashable, Codable, Sendable {
        case copy
        case createEmpty
        case writeText(String)

        private enum CodingKeys: String, CodingKey {
            case type
            case payload
        }

        private enum Kind: String, Codable, Sendable {
            case copy
            case createEmpty
            case writeText
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let kind = try container.decode(Kind.self, forKey: .type)
            switch kind {
            case .copy:
                self = .copy
            case .createEmpty:
                self = .createEmpty
            case .writeText:
                let text = try container.decode(String.self, forKey: .payload)
                self = .writeText(text)
            }
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            switch self {
            case .copy:
                try container.encode(Kind.copy, forKey: .type)
            case .createEmpty:
                try container.encode(Kind.createEmpty, forKey: .type)
            case let .writeText(text):
                try container.encode(Kind.writeText, forKey: .type)
                try container.encode(text, forKey: .payload)
            }
        }
    }

    public let id: UUID
    public var displayName: String
    public var fileExtension: String
    public var uniformTypeIdentifier: String
    public var isDefault: Bool
    public var source: Source?
    public var contentStrategy: ContentStrategy

    public init(
        id: UUID = UUID(),
        displayName: String,
        fileExtension: String,
        uniformTypeIdentifier: String,
        isDefault: Bool,
        source: Source? = nil,
        contentStrategy: ContentStrategy
    ) {
        self.id = id
        self.displayName = displayName
        self.fileExtension = fileExtension
        self.uniformTypeIdentifier = uniformTypeIdentifier
        self.isDefault = isDefault
        self.source = source
        self.contentStrategy = contentStrategy
    }

    public var preferredFilename: String {
        "新建文件.\(fileExtension)"
    }
}

