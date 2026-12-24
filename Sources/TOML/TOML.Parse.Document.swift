extension TOML.Parse {
    struct Document<Value: Shape> {
        let bytes: [UInt8]
        let depth: UInt
        var position = 0
        var faults: [Fault] = []

        init(_ bytes: [UInt8], depth: UInt) throws(Fault) {
            do throws(UTF8.ValidationError) {
                _ = try UTF8Span(validating: bytes.span)
            } catch {
                throw Fault(.invalidEncoding, at: error.byteOffsets.lowerBound)
            }
            self.bytes = bytes
            self.depth = depth
        }
    }
}

extension TOML.Parse.Document {
    typealias Tree = TOML.Parse.Tree<Value>

    mutating func parse() throws(TOML.Parse.Fault) -> Value.Members {
        if bytes.starts(with: [0xEF, 0xBB, 0xBF]) { position = 3 }
        var tree = Tree(.document, depth: depth)
        var table = Tree.root
        while position < bytes.count {
            skipSpace()
            switch peek() {
            case nil, UInt8(ascii: "#"), UInt8(ascii: "\n"), UInt8(ascii: "\r"):
                break

            case UInt8(ascii: "["):
                let start = position
                position += 1
                let isElement = skip("[")
                let path = try path()
                try expect("]")
                if isElement { try expect("]") }
                let place = start..<position
                table = isElement ? try tree.element(path, at: place) : try tree.header(path, at: place)

            default:
                try entry(into: &tree, table, level: 0)
            }
            try endLine()
        }
        return tree.members(of: Tree.root)
    }

    mutating func entry(
        into tree: inout Tree,
        _ table: Int,
        level: UInt
    ) throws(TOML.Parse.Fault) {
        let path = try path()
        try expect("=")
        skipSpace()
        try tree.set(try value(level: level + tree.level(of: table, under: path)), at: path, in: table)
    }

    private mutating func path() throws(TOML.Parse.Fault) -> [TOML.Parse.Part] {
        var path: [TOML.Parse.Part] = []
        repeat {
            skipSpace()
            let start = position
            let key = try key()
            path.append(.init(key: key, place: start..<position))
            skipSpace()
        } while skip(".")
        return path
    }
}
