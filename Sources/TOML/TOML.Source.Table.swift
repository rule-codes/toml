extension TOML.Source {
    public struct Table: Sendable {
        public let definition: Definition
        public internal(set) var entries: [Entry] = []

        init(_ definition: Definition) {
            self.definition = definition
        }
    }
}

extension TOML.Source.Table {
    public subscript(key: TOML.Key) -> TOML.Source.Item? {
        entries.first { $0.key == key }?.item
    }
}
