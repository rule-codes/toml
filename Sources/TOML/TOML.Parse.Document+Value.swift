internal import ASCII

extension TOML.Parse.Document {
    mutating func value(level: UInt) throws(TOML.Parse.Fault) -> Value {
        var level = level
        reading: while true {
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
                    level &+= 1
                    continue
                }
                value = .array([], at: place(from: start))

            case UInt8(ascii: "{"):
                let start = try opening(level: level)
                var tree = Tree(.inline, depth: depth &- level)
                guard skip("}") else {
                    let path = try assignment()
                    open.append(Frame(start: start, level: level, content: .table(tree, path)))
                    level &+= tree.level(of: Tree.root, under: path)
                    continue
                }
                value = .table(tree.finish(), at: place(from: start))

            default:
                value = try plain()
            }
            while let frame = open.popLast() {
                let start = frame.start
                let outer = frame.level
                switch (consume frame).content {
                case .array(var elements):
                    elements.append(value)
                    try separate(before: "]")
                    guard skip("]") else {
                        level = outer &+ 1
                        open.append(Frame(start: start, level: outer, content: .array(elements)))
                        continue reading
                    }
                    value = .array(elements, at: place(from: start))

                case .table(var tree, let path):
                    try tree.set(value, at: path, in: Tree.root)
                    try separate(before: "}")
                    guard skip("}") else {
                        let path = try assignment()
                        level = outer &+ tree.level(of: Tree.root, under: path)
                        open.append(Frame(start: start, level: outer, content: .table(tree, path)))
                        continue reading
                    }
                    value = .table(tree.finish(), at: place(from: start))
                }
            }
            return value
        }
    }

    private mutating func opening(level: UInt) throws(TOML.Parse.Fault) -> Int {
        guard level <= depth else { throw fault(.depthLimit) }
        let start = position
        advance()
        skipLines()
        return start
    }

    private mutating func string(_ quote: Unicode.Scalar) throws(TOML.Parse.Fault) -> Value {
        let start = position
        let hasLines = skip(three: quote)
        if !hasLines { advance() }
        do throws(TOML.Parse.Fault) {
            let text = hasLines ? try lines(until: quote) : quote == "'" ? try literal() : try basic()
            guard hasLines, isNext(quote) else { return .scalar(.string(text), at: place(from: start)) }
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
        return try .faulty(fault, at: place(from: start))
    }

    private mutating func separate(before end: Unicode.Scalar) throws(TOML.Parse.Fault) {
        skipLines()
        guard skip(",") else {
            guard isNext(end) else { throw unexpected }
            return
        }
        skipLines()
    }

    private mutating func plain() throws(TOML.Parse.Fault) -> Value {
        let start = position
        skipPlain()
        guard position > start else { throw unexpected }
        let date = text(from: start)
        if date.count == 10, date.dropFirst(4).first == UInt8(ascii: "-"),
            isNext(" "), peek(1).map(ASCII.Classification.isDigit) == true
        {
            advance()
            skipPlain()
        }
        do throws(TOML.Parse.Error.Reason) {
            return .scalar(try TOML.Parse.Plain(text(from: start)).value(), at: place(from: start))
        } catch {
            return try faulty(.init(error, at: start), from: start)
        }
    }

    private mutating func skipPlain() {
        while let byte = peek(),
            TOML.Parse.isBare(byte) || byte == UInt8(ascii: "+") || byte == UInt8(ascii: ".") || byte == UInt8(ascii: ":")
        {
            advance()
        }
    }
}
