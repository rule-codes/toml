public import Byte
internal import Ordinal
public import Text

extension TOML.Parse {
    public static func location(
        of path: [TOML.Step],
        in bytes: some Swift::Collection<Byte>,
        limits: TOML.Limits = .default
    ) -> Text.Location? {
        let octets = bytes.map(\.bitPattern)
        guard UInt(octets.count) <= limits.bytes else { return nil }
        var offsets: [[TOML.Step]: Int]
        do throws(Fault) {
            var document = try Document(octets, depth: limits.depth)
            document.offsets = [[]: 0]
            _ = try document.parse()
            offsets = document.offsets ?? [:]
        } catch {
            return nil
        }
        var path = path
        while offsets[path] == nil, !path.isEmpty {
            path.removeLast()
        }
        return location(at: offsets[path] ?? 0, in: octets)
    }

    static func location(at offset: Int, in octets: [UInt8]) -> Text.Location {
        let map = Text.Line.Map(scanning: octets.prefix(offset).map(Byte.init(bitPattern:)))
        return map.location(for: Text.Position(_unchecked: Ordinal(UInt(offset))))
    }
}
