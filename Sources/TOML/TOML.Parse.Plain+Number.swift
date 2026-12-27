extension TOML.Parse.Plain {
    func number() throws(TOML.Parse.Error.Reason) -> TOML.Value {
        if let radix { return try integer(bytes.dropFirst(2), sign: "", radix: radix) }
        let isNegative = bytes.first == UInt8(ascii: "-")
        let sign = isNegative ? "-" : ""
        let body = bytes.dropFirst(isNegative || bytes.first == UInt8(ascii: "+") ? 1 : 0)
        let whole = body.prefix { $0 != UInt8(ascii: ".") && !Self.isExponent($0) }
        let isPadded = whole.count > 1 && whole.first == UInt8(ascii: "0")
        if whole.count == body.count {
            guard !isPadded else { throw .invalidValue }
            return try integer(body, sign: sign, radix: 10)
        }

        var text = sign + (try digits(whole, radix: 10))
        var rest = body.dropFirst(whole.count)
        if rest.first == UInt8(ascii: ".") {
            let fraction = rest.dropFirst().prefix { !Self.isExponent($0) }
            text += "." + (try digits(fraction, radix: 10))
            rest = rest.dropFirst(1 + fraction.count)
        }
        if !rest.isEmpty {
            rest = rest.dropFirst()
            text += "e"
            if rest.first == UInt8(ascii: "+") || rest.first == UInt8(ascii: "-") {
                text += String(decoding: rest.prefix(1), as: UTF8.self)
                rest = rest.dropFirst()
            }
            text += try digits(rest, radix: 10)
        }
        guard !isPadded, let value = Double(text) else { throw .invalidValue }
        return .float(value)
    }

    private var radix: Int? {
        guard bytes.first == UInt8(ascii: "0") else { return nil }
        return switch bytes.dropFirst().first.map(Unicode.Scalar.init) {
        case "x": 16
        case "o": 8
        case "b": 2
        default: nil
        }
    }

    private func integer(
        _ body: ArraySlice<UInt8>,
        sign: String,
        radix: Int
    ) throws(TOML.Parse.Error.Reason) -> TOML.Value {
        guard let value = Int64(sign + (try digits(body, radix: radix)), radix: radix) else {
            throw .integerOverflow
        }
        return .integer(value)
    }

    private func digits(
        _ body: ArraySlice<UInt8>,
        radix: Int
    ) throws(TOML.Parse.Error.Reason) -> String {
        let groups = body.split(separator: UInt8(ascii: "_"), omittingEmptySubsequences: false)
        let isValid = groups.allSatisfy { group in
            !group.isEmpty
                && group.allSatisfy { Character(Unicode.Scalar($0)).hexDigitValue.map { $0 < radix } == true }
        }
        guard isValid else { throw .invalidValue }
        return String(decoding: groups.joined(), as: UTF8.self)
    }

    private static func isExponent(_ byte: UInt8) -> Bool {
        byte == UInt8(ascii: "e") || byte == UInt8(ascii: "E")
    }
}
