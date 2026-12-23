internal import ASCII

extension TOML.Parse.Document {
    mutating func value(level: UInt) throws(TOML.Parse.Fault) -> TOML.Value {
        offsets?[steps] = position
        switch peek() {
        case UInt8(ascii: "\""):
            if skip(three: "\"") { return .string(try lines(until: "\"")) }
            position += 1
            return .string(try basic())

        case UInt8(ascii: "'"):
            if skip(three: "'") { return .string(try lines(until: "'")) }
            position += 1
            return .string(try literal())

        case UInt8(ascii: "["):
            return .array(try array(level: level))

        case UInt8(ascii: "{"):
            return .table(try inline(level: level))

        default:
            return try plain()
        }
    }

    private mutating func array(level: UInt) throws(TOML.Parse.Fault) -> [TOML.Value] {
        guard level <= depth else { throw fault(.depthLimit) }
        position += 1
        var array: [TOML.Value] = []
        skipLines()
        while !skip("]") {
            if offsets != nil { steps.append(.index(array.count)) }
            array.append(try value(level: level + 1))
            if offsets != nil { steps.removeLast() }
            try separate(before: "]")
        }
        return array
    }

    private mutating func inline(level: UInt) throws(TOML.Parse.Fault) -> TOML.Table {
        guard level <= depth else { throw fault(.depthLimit) }
        position += 1
        var tree = TOML.Parse.Tree(depth: depth - level)
        skipLines()
        while !skip("}") {
            try entry(into: &tree, TOML.Parse.Tree.root, level: level)
            try separate(before: "}")
        }
        return tree.table(TOML.Parse.Tree.root)
    }

    private mutating func separate(before end: Unicode.Scalar) throws(TOML.Parse.Fault) {
        skipLines()
        guard skip(",") else {
            guard peek() == UInt8(ascii: end) else { throw unexpected }
            return
        }
        skipLines()
    }

    private mutating func plain() throws(TOML.Parse.Fault) -> TOML.Value {
        let start = position
        skipPlain()
        guard position > start else { throw unexpected }
        if position - start == 10, bytes[start + 4] == UInt8(ascii: "-"),
            peek() == UInt8(ascii: " "), peek(1).map(ASCII.Classification.isDigit) == true
        {
            position += 1
            skipPlain()
        }
        do throws(TOML.Parse.Error.Reason) {
            return try TOML.Parse.Plain(bytes[start..<position]).value()
        } catch {
            throw .init(error, at: start)
        }
    }

    private mutating func skipPlain() {
        while let byte = peek(),
            Self.isBare(byte) || byte == UInt8(ascii: "+") || byte == UInt8(ascii: ".") || byte == UInt8(ascii: ":")
        {
            position += 1
        }
    }
}
