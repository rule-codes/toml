public import Text

extension TOML.Source {
    public struct Entry: Sendable {
        public let key: TOML.Key
        public let item: Item
        let octets: Range<Int>
    }
}

extension TOML.Source.Entry {
    public var range: Text.Range { .init(octets: octets) }
}
