extension TOML {
    // UNFROZEN: a set of limits that grows with each resource the parser bounds.
    public struct Limits: Sendable, Hashable {
        public let bytes: UInt
        public let depth: UInt

        public init(bytes: UInt = 16 * 1024 * 1024, depth: UInt = .max) {
            self.bytes = bytes
            self.depth = depth
        }
    }
}

extension TOML.Limits {
    public static let `default` = Self()
}
