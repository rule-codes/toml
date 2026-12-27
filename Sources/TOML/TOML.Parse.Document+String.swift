internal import ASCII

extension TOML.Parse.Document {
    mutating func key() throws(TOML.Parse.Fault) -> TOML.Key {
        if skip("\"") { return .init(try basic()) }
        if skip("'") { return .init(try literal()) }
        let start = position
        while let byte = peek(), TOML.Parse.isBare(byte) {
            advance()
        }
        guard position > start else { throw unexpected }
        return .init(String(decoding: text(from: start), as: UTF8.self))
    }

    mutating func basic() throws(TOML.Parse.Fault) -> String {
        var text: [UInt8] = []
        while !skip("\"") {
            if isNext("\\") {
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
                text += self.text(from: start)
            } else if quote == "\"", isNext("\\") {
                if !skipBreak() { try escape(into: &text) }
            } else {
                text.append(try character())
            }
        }
        for _ in 0..<2 {
            guard let byte = peek(), skip(quote) else { break }
            text.append(byte)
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
            advance(quote == "\"" && byte == UInt8(ascii: "\\") ? 2 : 1)
        }
        return false
    }

    private mutating func character() throws(TOML.Parse.Fault) -> UInt8 {
        guard let byte = peek(), Self.isText(byte) else { throw unexpected }
        advance()
        return byte
    }

    private mutating func skipBreak() -> Bool {
        let start = position
        advance()
        skipSpace()
        guard skipNewline() else {
            position = start
            return false
        }
        repeat { skipSpace() } while skipNewline()
        return true
    }

    private mutating func escape(into text: inout [UInt8]) throws(TOML.Parse.Fault) {
        let start = position
        advance()
        guard let byte = peek() else { throw unexpected }
        advance()
        let scalar: Unicode.Scalar? =
            switch Unicode.Scalar(byte) {
            case "\"", "\\": Unicode.Scalar(byte)
            case "b": "\u{8}"
            case "e": "\u{1B}"
            case "f": "\u{C}"
            case "n": "\n"
            case "r": "\r"
            case "t": "\t"
            case "x": hexadecimal(digits: 2)
            case "u": hexadecimal(digits: 4)
            case "U": hexadecimal(digits: 8)
            default: nil
            }
        guard let scalar else {
            position = start
            throw fault(.invalidEscape)
        }
        text += String(Character(scalar)).utf8
    }

    private mutating func hexadecimal(digits: Int) -> Unicode.Scalar? {
        let start = position
        advance(digits)
        let text = text(from: start)
        guard text.count == digits, text.allSatisfy(ASCII.Classification.isHexDigit) else { return nil }
        return UInt32(String(decoding: text, as: UTF8.self), radix: 16).flatMap(Unicode.Scalar.init)
    }
}
