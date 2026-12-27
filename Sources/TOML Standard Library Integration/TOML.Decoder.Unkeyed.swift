internal import TOML

extension TOML.Decoder {
    internal struct Unkeyed {
        internal let array: [TOML.Value]
        internal let decoder: TOML.Decoder
        internal var currentIndex: Int = 0
    }
}

extension TOML.Decoder.Unkeyed {
    internal func peek<T>(_ type: T.Type) throws(DecodingError) -> TOML.Decoder {
        guard currentIndex >= 0, currentIndex < array.count else {
            throw DecodingError(
                missing: type,
                DecodingError.Context(
                    codingPath: codingPath + [TOML.Position.index(currentIndex)],
                    debugDescription: "Unkeyed container is at end: \(array.count) element(s) available."
                )
            )
        }
        return decoder.child(array[currentIndex], at: TOML.Position.index(currentIndex))
    }
}

extension TOML.Decoder.Unkeyed: UnkeyedDecodingContainer {
    internal var codingPath: [any CodingKey] { decoder.codingPath }

    internal var count: Int? { array.count }

    internal var isAtEnd: Swift::Bool { currentIndex >= array.count }

    internal mutating func decodeNil() throws(DecodingError) -> Swift::Bool {
        _ = try peek(Any?.self)
        return false
    }

    internal mutating func decode(_ type: Swift::Bool.Type) throws(DecodingError) -> Swift::Bool {
        let decoded = try peek(type).bool()
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: Swift::String.Type) throws(DecodingError) -> Swift::String {
        let decoded = try peek(type).string()
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: Double.Type) throws(DecodingError) -> Double {
        let decoded = try peek(type).floating(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: Float.Type) throws(DecodingError) -> Float {
        let decoded = try peek(type).floating(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: Int.Type) throws(DecodingError) -> Int {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: Int8.Type) throws(DecodingError) -> Int8 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: Int16.Type) throws(DecodingError) -> Int16 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: Int32.Type) throws(DecodingError) -> Int32 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: Int64.Type) throws(DecodingError) -> Int64 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: Int128.Type) throws(DecodingError) -> Int128 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: UInt.Type) throws(DecodingError) -> UInt {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: UInt8.Type) throws(DecodingError) -> UInt8 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: UInt16.Type) throws(DecodingError) -> UInt16 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: UInt32.Type) throws(DecodingError) -> UInt32 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: UInt64.Type) throws(DecodingError) -> UInt64 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode(_ type: UInt128.Type) throws(DecodingError) -> UInt128 {
        let decoded = try peek(type).integer(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func decode<T: Swift.Decodable>(_ type: T.Type) throws(DecodingError) -> T {
        let decoded = try peek(type).decoded(type)
        currentIndex += 1
        return decoded
    }

    internal mutating func nestedContainer<Nested: CodingKey>(
        keyedBy type: Nested.Type
    ) throws(DecodingError) -> KeyedDecodingContainer<Nested> {
        let container = try peek(KeyedDecodingContainer<Nested>.self).container(keyedBy: type)
        currentIndex += 1
        return container
    }

    internal mutating func nestedUnkeyedContainer() throws(DecodingError) -> any UnkeyedDecodingContainer {
        let container = try peek((any UnkeyedDecodingContainer).self).unkeyedContainer()
        currentIndex += 1
        return container
    }

    internal mutating func superDecoder() throws(DecodingError) -> any Swift.Decoder {
        let decoder = try peek((any Swift.Decoder).self)
        currentIndex += 1
        return decoder
    }
}
