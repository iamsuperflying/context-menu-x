import Foundation

@dynamicMemberLookup
public struct UnsafeSendable<T: Any>: @unchecked Sendable {
    public let value: T

    public init(_ value: T) {
        self.value = value
    }

    public subscript<Property>(dynamicMember keyPath: KeyPath<T, Property>) -> Property {
        value[keyPath: keyPath]
    }
}
