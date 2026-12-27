internal import ASCII

extension TOML.Parse.Document {
    func peek(_ distance: Int = 0) -> UInt8? {
        let index = position &+ distance
        return index >= 0 && index < bytes.count ? bytes[index] : nil
    }

    func isNext(_ scalar: Unicode.Scalar, after distance: Int = 0) -> Bool {
        peek(distance).map(Unicode.Scalar.init) == scalar
    }

    mutating func advance(_ count: Int = 1) {
        position = min(position &+ count, bytes.count)
    }

    func place(from start: Int) -> Range<Int> {
        start..<max(start, position)
    }

    func text(from start: Int) -> ArraySlice<UInt8> {
        bytes.dropFirst(max(start, 0)).prefix(max(position &- start, 0))
    }

    func fault(_ reason: TOML.Parse.Error.Reason) -> TOML.Parse.Fault {
        .init(reason, at: position)
    }

    var unexpected: TOML.Parse.Fault {
        fault(position < bytes.count ? .unexpectedCharacter : .unexpectedEnd)
    }

    mutating func skip(_ scalar: Unicode.Scalar) -> Bool {
        guard isNext(scalar) else { return false }
        advance()
        return true
    }

    mutating func skip(three scalar: Unicode.Scalar) -> Bool {
        guard isNext(scalar), isNext(scalar, after: 1), isNext(scalar, after: 2) else { return false }
        advance(3)
        return true
    }

    mutating func expect(_ scalar: Unicode.Scalar) throws(TOML.Parse.Fault) {
        guard skip(scalar) else { throw unexpected }
    }

    mutating func skipSpace() {
        while isNext(" ") || isNext("\t") {
            advance()
        }
    }

    mutating func skipNewline() -> Bool {
        if skip("\n") { return true }
        guard isNext("\r"), isNext("\n", after: 1) else { return false }
        advance(2)
        return true
    }

    mutating func skipComment() {
        guard isNext("#") else { return }
        while let byte = peek(), Self.isText(byte) {
            advance()
        }
    }

    mutating func skipLines() {
        repeat {
            skipSpace()
            skipComment()
        } while skipNewline()
    }

    mutating func endLine() throws(TOML.Parse.Fault) {
        skipSpace()
        skipComment()
        guard skipNewline() || position == bytes.count else { throw unexpected }
    }

    static func isText(_ byte: UInt8) -> Bool {
        byte >= 0x20 && byte != 0x7F || byte == UInt8(ascii: "\t")
    }
}

extension TOML.Parse {
    static func isBare(_ byte: UInt8) -> Bool {
        ASCII.Classification.isAlphanumeric(byte) || byte == UInt8(ascii: "-") || byte == UInt8(ascii: "_")
    }
}
