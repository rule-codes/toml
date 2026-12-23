extension TOML.Parse.Error {
    // UNFROZEN: a list of failures that grows with the checks the parser makes.
    public enum Reason: Swift::Error, Hashable {
        case byteLimit
        case depthLimit
        case invalidEncoding
        case unexpectedCharacter
        case unexpectedEnd
        case invalidEscape
        case invalidValue
        case invalidDateTime
        case integerOverflow
        case duplicateKey(TOML.Key)
        case closedTable(TOML.Key)
    }
}

extension TOML.Parse.Error.Reason: CustomStringConvertible {
    public var description: String {
        switch self {
        case .byteLimit: "the document is longer than the limit"
        case .depthLimit: "tables and arrays are nested deeper than the limit"
        case .invalidEncoding: "the bytes are not UTF-8"
        case .unexpectedCharacter: "this character may not stand here"
        case .unexpectedEnd: "the document ends too early"
        case .invalidEscape: "this escape sequence is not one of TOML's"
        case .invalidValue: "this is not a value"
        case .invalidDateTime: "this is not a date or time that exists"
        case .integerOverflow: "this integer does not fit in 64 bits"
        case .duplicateKey(let key): "the key \(TOML.Write.key(key)) is defined twice"
        case .closedTable(let key): "\(TOML.Write.key(key)) is not a table that can be added to here"
        }
    }
}
