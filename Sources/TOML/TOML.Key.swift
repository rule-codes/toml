extension TOML {
    public struct Key: Sendable {
        public let text: String

        public init(_ text: String) {
            self.text = text
        }
    }
}

extension TOML.Key: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.text.utf8.elementsEqual(rhs.text.utf8)
    }
}

extension TOML.Key: Hashable {
    public func hash(into hasher: inout Hasher) {
        for byte in text.utf8 {
            hasher.combine(byte)
        }
        hasher.combine(UInt8.max)
    }
}

extension TOML.Key: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self.init(value)
    }
}

extension TOML.Key: CustomStringConvertible {
    public var description: String { text }
}
