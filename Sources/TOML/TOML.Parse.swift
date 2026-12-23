public import Byte
internal import Ordinal
internal import Text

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
            let map = Text.Line.Map(scanning: octets.prefix(error.offset).map(Byte.init(bitPattern:)))
            throw Error(
                reason: error.reason,
                location: map.location(for: Text.Position(_unchecked: Ordinal(UInt(error.offset))))
            )
        }
    }
}
