extension TOML {
    public struct Source: Sendable {
        public let table: Table
        public let faults: [TOML.Parse.Error]
    }
}
