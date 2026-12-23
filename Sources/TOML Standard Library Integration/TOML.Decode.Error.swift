public import TOML
public import Text

extension TOML.Decode {
    public struct Error: Swift::Error {
        public let location: Text.Location
        public let underlying: (any Swift::Error)?

        public init(location: Text.Location, underlying: (any Swift::Error)? = nil) {
            self.location = location
            self.underlying = underlying
        }
    }
}
