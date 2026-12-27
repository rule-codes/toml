public import Byte
public import Text

extension TOML.Parse {
    public static func location(
        of path: [TOML.Step],
        in bytes: some Swift::Collection<Byte>,
        limits: TOML.Limits = .default
    ) throws(TOML.Parse.Error) -> Text.Location {
        let octets = bytes.map(\.bitPattern)
        let source = try source(octets: octets, limits: limits)
        if let fault = source.faults.first { throw fault }
        return location(at: source.offset(of: path), in: octets)
    }

    static func location(at offset: Int, in octets: [UInt8]) -> Text.Location {
        let read = octets.prefix(max(offset, 0)).map(Byte.init(bitPattern:))
        return Text.Location(of: read.endIndex, in: read[...])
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
                case (.index(let index), .array(let items)): index < 0 ? nil : items.dropFirst(index).first
                default: nil
                }
            guard let next else { break }
            offset = next.octets.lowerBound
            content = next.content
        }
        return offset
    }
}
