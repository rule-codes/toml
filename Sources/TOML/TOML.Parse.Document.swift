extension TOML.Parse {
    struct Document {
        let bytes: [UInt8]
        let depth: UInt
        var position = 0
        var steps: [TOML.Step] = []
        var offsets: [[TOML.Step]: Int]?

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
    mutating func parse() throws(TOML.Parse.Fault) -> TOML.Table {
        if bytes.starts(with: [0xEF, 0xBB, 0xBF]) { position = 3 }
        var tree = TOML.Parse.Tree(depth: depth)
        var table = TOML.Parse.Tree.root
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
                table = isElement ? try tree.element(path) : try tree.header(path)
                if offsets != nil {
                    steps = tree.steps(to: path)
                    offsets?[steps] = start
                }

            default:
                try entry(into: &tree, table, level: 0)
            }
            try endLine()
        }
        return tree.table(TOML.Parse.Tree.root)
    }

    mutating func entry(
        into tree: inout TOML.Parse.Tree,
        _ table: Int,
        level: UInt
    ) throws(TOML.Parse.Fault) {
        let path = try path()
        try expect("=")
        skipSpace()
        let base = steps
        if offsets != nil {
            for part in path {
                steps.append(.key(part.key))
                if offsets?[steps] == nil { offsets?[steps] = part.offset }
            }
        }
        try tree.set(try value(level: level + tree.level(of: table, under: path)), at: path, in: table)
        steps = base
    }

    private mutating func path() throws(TOML.Parse.Fault) -> [TOML.Parse.Tree.Part] {
        var path: [TOML.Parse.Tree.Part] = []
        repeat {
            skipSpace()
            let offset = position
            path.append((key: try key(), offset: offset))
            skipSpace()
        } while skip(".")
        return path
    }
}
