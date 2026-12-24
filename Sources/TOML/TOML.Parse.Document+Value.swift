internal import ASCII

extension TOML.Parse.Document {
    mutating func value(level: UInt) throws(TOML.Parse.Fault) -> Value {
        switch peek() {
        case UInt8(ascii: "\""): try string("\"")
        case UInt8(ascii: "'"): try string("'")
        case UInt8(ascii: "["): try array(level: level)
        case UInt8(ascii: "{"): try inline(level: level)
        default: try plain()
        }
    }

    private mutating func string(_ quote: Unicode.Scalar) throws(TOML.Parse.Fault) -> Value {
        let start = position
        let hasLines = skip(three: quote)
        if !hasLines { position += 1 }
        do throws(TOML.Parse.Fault) {
            let text = hasLines ? try lines(until: quote) : quote == "'" ? try literal() : try basic()
            guard hasLines, peek() == UInt8(ascii: quote) else { return .scalar(.string(text), at: start..<position) }
            let fault = unexpected
            while skip(quote) {}
            return try faulty(fault, from: start)
        } catch {
            guard skipString(quote, hasLines: hasLines) else { throw error }
            return try faulty(error, from: start)
        }
    }

    private mutating func faulty(_ fault: TOML.Parse.Fault, from start: Int) throws(TOML.Parse.Fault) -> Value {
        faults.append(fault)
        return try .faulty(fault, at: start..<position)
    }

    private mutating func array(level: UInt) throws(TOML.Parse.Fault) -> Value {
        guard level <= depth else { throw fault(.depthLimit) }
        let start = position
        position += 1
        var array: [Value] = []
        skipLines()
        while !skip("]") {
            array.append(try value(level: level + 1))
            try separate(before: "]")
        }
        return .array(array, at: start..<position)
    }

    private mutating func inline(level: UInt) throws(TOML.Parse.Fault) -> Value {
        guard level <= depth else { throw fault(.depthLimit) }
        let start = position
        position += 1
        var tree = Tree(.inline, depth: depth - level)
        skipLines()
        while !skip("}") {
            try entry(into: &tree, Tree.root, level: level)
            try separate(before: "}")
        }
        return .table(tree.members(of: Tree.root), at: start..<position)
    }

    private mutating func separate(before end: Unicode.Scalar) throws(TOML.Parse.Fault) {
        skipLines()
        guard skip(",") else {
            guard peek() == UInt8(ascii: end) else { throw unexpected }
            return
        }
        skipLines()
    }

    private mutating func plain() throws(TOML.Parse.Fault) -> Value {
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
            return .scalar(try TOML.Parse.Plain(bytes[start..<position]).value(), at: start..<position)
        } catch {
            return try faulty(.init(error, at: start), from: start)
        }
    }

    private mutating func skipPlain() {
        while let byte = peek(),
            TOML.Parse.isBare(byte) || byte == UInt8(ascii: "+") || byte == UInt8(ascii: ".") || byte == UInt8(ascii: ":")
        {
            position += 1
        }
    }
}
