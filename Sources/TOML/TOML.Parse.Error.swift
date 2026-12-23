public import Text

extension TOML.Parse {
    public struct Error: Swift::Error, Hashable {
        public let reason: Reason
        public let location: Text.Location

        public init(reason: Reason, location: Text.Location) {
            self.reason = reason
            self.location = location
        }
    }
}

extension TOML.Parse.Error: CustomStringConvertible {
    public var description: String {
        "\(location): \(reason)"
    }
}
