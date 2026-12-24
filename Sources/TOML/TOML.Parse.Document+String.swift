internal import ASCII

extension TOML.Parse.Document {
    mutating func key() throws(TOML.Parse.Fault) -> TOML.Key {
        if skip("\"") { return .init(try basic()) }
        if skip("'") { return .init(try literal()) }
        let start = position
        while let byte = peek(), TOML.Parse.isBare(byte) {
            position += 1
        }
        guard position > start else { throw unexpected }
        return .init(String(decoding: bytes[start..<position], as: UTF8.self))
    }

    mutating func basic() throws(TOML.Parse.Fault) -> String {
        var text: [UInt8] = []
        while !skip("\"") {
            if peek() == UInt8(ascii: "\\") {
                try escape(into: &text)
            } else {
                text.append(try character())
            }
        }
        return String(decoding: text, as: UTF8.self)
    }

    mutating func literal() throws(TOML.Parse.Fault) -> String {
        var text: [UInt8] = []
        while !skip("'") {
            text.append(try character())
        }
        return String(decoding: text, as: UTF8.self)
    }

    mutating func lines(until quote: Unicode.Scalar) throws(TOML.Parse.Fault) -> String {
        var text: [UInt8] = []
        _ = skipNewline()
        while !skip(three: quote) {
            let start = position
            if skipNewline() {
                text += bytes[start..<position]
            } else if quote == "\"", peek() == UInt8(ascii: "\\") {
                if !skipBreak() { try escape(into: &text) }
            } else {
                text.append(try character())
            }
        }
        for _ in 0..<2 where skip(quote) {
            text.append(UInt8(ascii: quote))
        }
        return String(decoding: text, as: UTF8.self)
    }

    mutating func skipString(_ quote: Unicode.Scalar, hasLines: Bool) -> Bool {
        while let byte = peek() {
            if hasLines, skip(three: quote) {
                while skip(quote) {}
                return true
            }
            if !hasLines {
                if skip(quote) { return true }
                if byte == UInt8(ascii: "\n") { return false }
            }
            position += quote == "\"" && byte == UInt8(ascii: "\\") ? 2 : 1
        }
        return false
    }

    private mutating func character() throws(TOML.Parse.Fault) -> UInt8 {
        guard let byte = peek(), Self.isText(byte) else { throw unexpected }
        position += 1
        return byte
    }

    private mutating func skipBreak() -> Bool {
        let start = position
        position += 1
        skipSpace()
        guard skipNewline() else {
            position = start
            return false
        }
        repeat { skipSpace() } while skipNewline()
        return true
    }

    private mutating func escape(into text: inout [UInt8]) throws(TOML.Parse.Fault) {
        guard let byte = peek(1) else {
            position += 1
            throw unexpected
        }
        let digits =
            switch Unicode.Scalar(byte) {
            case "x": 2
            case "u": 4
            case "U": 8
            default: 0
            }
        let scalar: Unicode.Scalar? =
            switch Unicode.Scalar(byte) {
            case "\"", "\\": Unicode.Scalar(byte)
            case "b": "\u{8}"
            case "e": "\u{1B}"
            case "f": "\u{C}"
            case "n": "\n"
            case "r": "\r"
            case "t": "\t"
            default: digits > 0 ? hexadecimal(digits: digits) : nil
            }
        guard let scalar else { throw fault(.invalidEscape) }
        text += Array(String(Character(scalar)).utf8)
        position += 2 + digits
    }

    private func hexadecimal(digits: Int) -> Unicode.Scalar? {
        let text = bytes.dropFirst(position + 2).prefix(digits)
        guard text.count == digits, text.allSatisfy(ASCII.Classification.isHexDigit) else { return nil }
        return UInt32(String(decoding: text, as: UTF8.self), radix: 16).flatMap(Unicode.Scalar.init)
    }
}
