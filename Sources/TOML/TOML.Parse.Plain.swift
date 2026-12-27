internal import ASCII

extension TOML.Parse {
    struct Plain {
        let bytes: ArraySlice<UInt8>

        init(_ bytes: ArraySlice<UInt8>) {
            self.bytes = bytes
        }
    }
}

extension TOML.Parse.Plain {
    func value() throws(TOML.Parse.Error.Reason) -> TOML.Value {
        switch String(decoding: bytes, as: UTF8.self) {
        case "true": return .boolean(true)
        case "false": return .boolean(false)
        case "inf", "+inf": return .float(.infinity)
        case "-inf": return .float(-.infinity)
        case "nan", "+nan": return .float(.nan)
        case "-nan": return .float(-Double.nan)
        default: break
        }
        if starts(digits: 4, before: "-") { return try date() }
        if starts(digits: 2, before: ":") { return try time() }
        return try number()
    }

    private func starts(digits count: Int, before mark: Unicode.Scalar) -> Bool {
        bytes.dropFirst(count).first.map(Unicode.Scalar.init) == mark
            && bytes.prefix(count).allSatisfy(ASCII.Classification.isDigit)
    }
}
