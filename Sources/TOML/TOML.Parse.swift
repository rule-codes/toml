public import Byte

extension TOML {
    public enum Parse {}
}

extension TOML.Parse {
    public static func table(
        _ bytes: some Swift::Collection<Byte>,
        limits: TOML.Limits = .default
    ) throws(TOML.Parse.Error) -> TOML.Table {
        try table(octets: bytes.map(\.bitPattern), limits: limits)
    }

    public static func table(
        _ text: String,
        limits: TOML.Limits = .default
    ) throws(TOML.Parse.Error) -> TOML.Table {
        try table(octets: Array(text.utf8), limits: limits)
    }

    private static func table(
        octets: [UInt8],
        limits: TOML.Limits
    ) throws(TOML.Parse.Error) -> TOML.Table {
        do throws(Fault) {
            guard UInt(octets.count) <= limits.bytes else {
                throw Fault(.byteLimit, at: Int(clamping: limits.bytes))
            }
            var document = try Document(octets, depth: limits.depth)
            return try document.parse()
        } catch {
            throw Error(reason: error.reason, location: location(at: error.offset, in: octets))
        }
    }
}
