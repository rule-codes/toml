internal import Calendar
internal import Calendar_Gregorian
internal import IETF_RFC_3339
internal import TOML
internal import Text

extension TOML {
    internal struct Decoder {
        internal let value: TOML.Value
        internal let codingPath: [any CodingKey]
        internal let userInfo: [CodingUserInfoKey: Any]
    }
}

extension TOML.Decoder: Swift.Decoder {
    internal func container<Key: CodingKey>(
        keyedBy type: Key.Type
    ) throws(DecodingError) -> KeyedDecodingContainer<Key> {
        guard case .table(let table) = value else { throw mismatch(KeyedDecodingContainer<Key>.self) }
        return KeyedDecodingContainer(TOML.Decoder.Keyed<Key>(table: table, decoder: self))
    }

    internal func unkeyedContainer() throws(DecodingError) -> any UnkeyedDecodingContainer {
        guard let array = value.array else { throw mismatch((any UnkeyedDecodingContainer).self) }
        return TOML.Decoder.Unkeyed(array: array, decoder: self)
    }

    internal func singleValueContainer() -> any SingleValueDecodingContainer {
        TOML.Decoder.Single(decoder: self)
    }
}

extension TOML.Decoder {
    internal func child(_ value: TOML.Value, at key: some CodingKey) -> TOML.Decoder {
        TOML.Decoder(value: value, codingPath: codingPath + [key], userInfo: userInfo)
    }

    internal var kind: Swift::String {
        switch value {
        case .string: "a string"
        case .integer: "an integer"
        case .float: "a float"
        case .boolean: "a boolean"
        case .dateTime: "an offset date-time"
        case .localDateTime: "a local date-time"
        case .localDate: "a local date"
        case .localTime: "a local time"
        case .array: "an array"
        case .table: "a table"
        }
    }

    internal func mismatch<T>(_ type: T.Type) -> DecodingError {
        DecodingError(
            mismatched: type,
            DecodingError.Context(
                codingPath: codingPath,
                debugDescription: "Expected to decode \(type) but found \(kind) instead."
            )
        )
    }

    internal func held<T>(_ held: (some Any)?, as type: T.Type) throws(DecodingError) -> T {
        guard let held = held as? T else { throw mismatch(type) }
        return held
    }
}

extension TOML.Decoder {
    internal func string() throws(DecodingError) -> Swift::String {
        try held(value.string, as: Swift::String.self)
    }

    internal func bool() throws(DecodingError) -> Swift::Bool {
        try held(value.boolean, as: Swift::Bool.self)
    }

    internal func integer<T: FixedWidthInteger>(_ type: T.Type) throws(DecodingError) -> T {
        guard case .integer(let integer) = value else { throw mismatch(type) }
        guard let exact = T(exactly: integer) else {
            throw DecodingError(
                corrupted: DecodingError.Context(
                    codingPath: codingPath,
                    debugDescription: "The integer \(integer) does not fit in \(type)."
                )
            )
        }
        return exact
    }

    internal func floating<T: BinaryFloatingPoint>(_ type: T.Type) throws(DecodingError) -> T {
        switch value {
        case .float(let float):
            let converted = T(float)
            guard converted.isFinite || !float.isFinite else { throw inexact(Swift::String(float), type) }
            return converted

        case .integer(let integer):
            guard let exact = T(exactly: integer) else { throw inexact(Swift::String(integer), type) }
            return exact

        default:
            throw mismatch(type)
        }
    }

    private func inexact<T>(_ number: Swift::String, _ type: T.Type) -> DecodingError {
        DecodingError(
            corrupted: DecodingError.Context(codingPath: codingPath, debugDescription: "The number \(number) does not fit in \(type).")
        )
    }
}

extension TOML.Decoder {
    internal func decoded<T: Swift.Decodable>(_ type: T.Type) throws(DecodingError) -> T {
        if type == IETF.RFC.`3339`.DateTime.self {
            guard case .dateTime(let dateTime) = value else { throw mismatch(type) }
            return try held(dateTime, as: type)
        }
        if type == Calendar.Gregorian.Moment.self {
            guard case .localDateTime(let moment) = value else { throw mismatch(type) }
            return try held(moment, as: type)
        }
        if type == Calendar.Gregorian.Date.self {
            guard case .localDate(let date) = value else { throw mismatch(type) }
            return try held(date, as: type)
        }
        if type == TOML.Time.self {
            guard case .localTime(let time) = value else { throw mismatch(type) }
            return try held(time, as: type)
        }
        do throws(any Swift::Error) {
            return try T(from: self)
        } catch let error as DecodingError {
            throw error
        } catch {
            throw DecodingError(
                corrupted: DecodingError.Context(
                    codingPath: codingPath,
                    debugDescription:
                        "\(type) threw an error that was not a DecodingError; "
                        + "it is preserved as the underlying error.",
                    underlyingError: error
                )
            )
        }
    }
}

extension TOML.Decoder {
    internal static func located(
        _ error: DecodingError,
        _ location: ([TOML.Step]) throws(DecodingError) -> Text.Location
    ) throws(DecodingError) -> DecodingError {
        func placed(_ context: DecodingError.Context) throws(DecodingError) -> DecodingError.Context {
            let steps = context.codingPath.map { key -> TOML.Step in
                if let position = key as? TOML.Position, let index = position.intValue { return .index(index) }
                return .key(TOML.Key(key.stringValue))
            }
            let location = try location(steps)
            return DecodingError.Context(
                codingPath: context.codingPath,
                debugDescription: "\(location): \(context.debugDescription)",
                underlyingError: TOML.Decode.Error(location: location, underlying: context.underlyingError)
            )
        }
        switch error {
        case .typeMismatch(let type, let context): return try DecodingError(mismatched: type, placed(context))
        case .valueNotFound(let type, let context): return try DecodingError(missing: type, placed(context))
        case .keyNotFound(let key, let context): return try DecodingError(missing: key, placed(context))
        case .dataCorrupted(let context): return try DecodingError(corrupted: placed(context))
        @unknown default: return error
        }
    }
}
