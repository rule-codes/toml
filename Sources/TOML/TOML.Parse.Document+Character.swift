internal import ASCII

extension TOML.Parse.Document {
    func peek(_ distance: Int = 0) -> UInt8? {
        let index = position + distance
        return index < bytes.count ? bytes[index] : nil
    }

    func fault(_ reason: TOML.Parse.Error.Reason) -> TOML.Parse.Fault {
        .init(reason, at: position)
    }

    var unexpected: TOML.Parse.Fault {
        fault(position < bytes.count ? .unexpectedCharacter : .unexpectedEnd)
    }

    mutating func skip(_ scalar: Unicode.Scalar) -> Bool {
        guard peek() == UInt8(ascii: scalar) else { return false }
        position += 1
        return true
    }

    mutating func skip(three scalar: Unicode.Scalar) -> Bool {
        let byte = UInt8(ascii: scalar)
        guard peek() == byte, peek(1) == byte, peek(2) == byte else { return false }
        position += 3
        return true
    }

    mutating func expect(_ scalar: Unicode.Scalar) throws(TOML.Parse.Fault) {
        guard skip(scalar) else { throw unexpected }
    }

    mutating func skipSpace() {
        while peek() == UInt8(ascii: " ") || peek() == UInt8(ascii: "\t") {
            position += 1
        }
    }

    mutating func skipNewline() -> Bool {
        if skip("\n") { return true }
        guard peek() == UInt8(ascii: "\r"), peek(1) == UInt8(ascii: "\n") else { return false }
        position += 2
        return true
    }

    mutating func skipComment() {
        guard peek() == UInt8(ascii: "#") else { return }
        while let byte = peek(), Self.isText(byte) {
            position += 1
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
