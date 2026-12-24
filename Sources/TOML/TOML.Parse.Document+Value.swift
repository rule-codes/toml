internal import ASCII

extension TOML.Parse.Document {
    mutating func value(level: UInt) throws(TOML.Parse.Fault) -> Value {
        var level = level
        while true {
            var value: Value
            switch peek() {
            case UInt8(ascii: "\""):
                value = try string("\"")

            case UInt8(ascii: "'"):
                value = try string("'")

            case UInt8(ascii: "["):
                let start = try opening(level: level)
                guard skip("]") else {
                    open.append(Frame(start: start, level: level, content: .array([])))
                    level += 1
                    continue
                }
                value = .array([], at: start..<position)

            case UInt8(ascii: "{"):
                let start = try opening(level: level)
                var tree = Tree(.inline, depth: depth - level)
                guard skip("}") else {
                    let path = try assignment()
                    open.append(Frame(start: start, level: level, content: .table(tree, path)))
                    level += tree.level(of: Tree.root, under: path)
                    continue
                }
                value = .table(tree.finish(), at: start..<position)

            default:
                value = try plain()
            }
            while true {
                guard var frame = open.popLast() else { return value }
                switch frame.content {
                case .array(var elements):
                    frame.content = .empty
                    elements.append(value)
                    try separate(before: "]")
                    if skip("]") {
                        value = .array(elements, at: frame.start..<position)
                        continue
                    }
                    level = frame.level + 1
                    frame.content = .array(elements)

                case .table(var tree, var path):
                    frame.content = .empty
                    try tree.set(value, at: path, in: Tree.root)
                    try separate(before: "}")
                    if skip("}") {
                        value = .table(tree.finish(), at: frame.start..<position)
                        continue
                    }
                    path = try assignment()
                    level = frame.level + tree.level(of: Tree.root, under: path)
                    frame.content = .table(tree, path)

                case .empty:
                    break
                }
                open.append(frame)
                break
            }
        }
    }

    private mutating func opening(level: UInt) throws(TOML.Parse.Fault) -> Int {
        guard level <= depth else { throw fault(.depthLimit) }
        let start = position
        position += 1
        skipLines()
        return start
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
