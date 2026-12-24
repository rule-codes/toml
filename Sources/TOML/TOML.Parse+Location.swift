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
        do throws(Error) {
            let source = try source(octets: octets, limits: limits)
            guard source.faults.isEmpty else { return nil }
            return location(at: source.offset(of: path), in: octets)
        } catch {
            return nil
        }
    }

    static func location(at offset: Int, in octets: [UInt8]) -> Text.Location {
        let map = Text.Line.Map(scanning: octets.prefix(offset).map(Byte.init(bitPattern:)))
        return map.location(for: Text.Position(_unchecked: Ordinal(UInt(offset))))
    }
}

extension TOML.Source {
    func offset(of path: [TOML.Step]) -> Int {
        var offset = 0
        var content = Item.Content.table(table)
        for step in path {
            let next: Item? =
                switch (step, content) {
                case (.key(let key), .table(let table)): table[key]
                case (.index(let index), .array(let items)) where items.indices.contains(index): items[index]
                default: nil
                }
            guard let next else { break }
            offset = next.octets.lowerBound
            content = next.content
        }
        return offset
    }
}
