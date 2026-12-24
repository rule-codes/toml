extension TOML.Parse {
    struct Document<Value: Shape> {
        let bytes: [UInt8]
        let depth: UInt
        let respelling: ((TOML.Key, Bool) -> TOML.Key)?
        var position = 0
        var faults: [Fault] = []
        var open: [Frame] = []

        init(_ bytes: [UInt8], depth: UInt, respelling: ((TOML.Key, Bool) -> TOML.Key)?) throws(Fault) {
            do throws(UTF8.ValidationError) {
                _ = try UTF8Span(validating: bytes.span)
            } catch {
                throw Fault(.invalidEncoding, at: error.byteOffsets.lowerBound)
            }
            self.bytes = bytes
            self.depth = depth
            self.respelling = respelling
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
                try entry(into: &tree, table)
            }
            try endLine()
        }
        return tree.finish()
    }

    mutating func entry(into tree: inout Tree, _ table: Int) throws(TOML.Parse.Fault) {
        let path = try assignment()
        try tree.set(try value(level: tree.level(of: table, under: path)), at: path, in: table)
    }

    mutating func assignment() throws(TOML.Parse.Fault) -> [TOML.Parse.Part] {
        let path = try path()
        try expect("=")
        skipSpace()
        return path
    }

    private mutating func path() throws(TOML.Parse.Fault) -> [TOML.Parse.Part] {
        var path: [TOML.Parse.Part] = []
        repeat {
            skipSpace()
            let start = position
            let isQuoted = peek() == UInt8(ascii: "\"") || peek() == UInt8(ascii: "'")
            var key = try key()
            if let respelling { key = respelling(key, isQuoted) }
            path.append(.init(key: key, place: start..<position))
            skipSpace()
        } while skip(".")
        return path
    }
}
