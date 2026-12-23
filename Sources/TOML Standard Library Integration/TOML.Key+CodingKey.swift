internal import TOML

extension TOML {
    internal struct Position {
        internal let stringValue: Swift::String
        internal let intValue: Int?
    }
}

extension TOML.Position: CodingKey {
    internal init?(stringValue: Swift::String) {
        self.init(stringValue: stringValue, intValue: nil)
    }

    internal init?(intValue: Int) {
        self.init(stringValue: "\(intValue)", intValue: intValue)
    }
}

extension TOML.Position {
    internal static let `super` = TOML.Position(stringValue: "super", intValue: nil)

    internal static func index(_ index: Int) -> TOML.Position {
        TOML.Position(stringValue: "\(index)", intValue: index)
    }
}
