internal import TOML

extension TOML.Decoder {
    internal struct Keyed<Key: CodingKey> {
        internal let table: TOML.Table
        internal let decoder: TOML.Decoder
    }
}

extension TOML.Decoder.Keyed {
    internal func decoder(for key: some CodingKey) throws(DecodingError) -> TOML.Decoder {
        guard let value = table[TOML.Key(key.stringValue)] else {
            throw DecodingError(
                missing: key,
                DecodingError.Context(
                    codingPath: codingPath,
                    debugDescription: "No value associated with key \(key.stringValue)."
                )
            )
        }
        return decoder.child(value, at: key)
    }
}

extension TOML.Decoder.Keyed: KeyedDecodingContainerProtocol {
    internal var codingPath: [any CodingKey] { decoder.codingPath }

    internal var allKeys: [Key] {
        table.keys.compactMap { Key(stringValue: $0.text) }
    }

    internal func contains(_ key: Key) -> Swift::Bool {
        table[TOML.Key(key.stringValue)] != nil
    }

    internal func decodeNil(forKey key: Key) throws(DecodingError) -> Swift::Bool {
        _ = try decoder(for: key)
        return false
    }

    internal func decode(_ type: Swift::Bool.Type, forKey key: Key) throws(DecodingError) -> Swift::Bool {
        try decoder(for: key).bool()
    }

    internal func decode(_ type: Swift::String.Type, forKey key: Key) throws(DecodingError) -> Swift::String {
        try decoder(for: key).string()
    }

    internal func decode(_ type: Double.Type, forKey key: Key) throws(DecodingError) -> Double {
        try decoder(for: key).floating(type)
    }

    internal func decode(_ type: Float.Type, forKey key: Key) throws(DecodingError) -> Float {
        try decoder(for: key).floating(type)
    }

    internal func decode(_ type: Int.Type, forKey key: Key) throws(DecodingError) -> Int {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int8.Type, forKey key: Key) throws(DecodingError) -> Int8 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int16.Type, forKey key: Key) throws(DecodingError) -> Int16 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int32.Type, forKey key: Key) throws(DecodingError) -> Int32 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int64.Type, forKey key: Key) throws(DecodingError) -> Int64 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: Int128.Type, forKey key: Key) throws(DecodingError) -> Int128 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt.Type, forKey key: Key) throws(DecodingError) -> UInt {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt8.Type, forKey key: Key) throws(DecodingError) -> UInt8 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt16.Type, forKey key: Key) throws(DecodingError) -> UInt16 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt32.Type, forKey key: Key) throws(DecodingError) -> UInt32 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt64.Type, forKey key: Key) throws(DecodingError) -> UInt64 {
        try decoder(for: key).integer(type)
    }

    internal func decode(_ type: UInt128.Type, forKey key: Key) throws(DecodingError) -> UInt128 {
        try decoder(for: key).integer(type)
    }

    internal func decode<T: Swift.Decodable>(_ type: T.Type, forKey key: Key) throws(DecodingError) -> T {
        try decoder(for: key).decoded(type)
    }

    internal func nestedContainer<Nested: CodingKey>(
        keyedBy type: Nested.Type,
        forKey key: Key
    ) throws(DecodingError) -> KeyedDecodingContainer<Nested> {
        try decoder(for: key).container(keyedBy: type)
    }

    internal func nestedUnkeyedContainer(forKey key: Key) throws(DecodingError) -> any UnkeyedDecodingContainer {
        try decoder(for: key).unkeyedContainer()
    }

    internal func superDecoder() throws(DecodingError) -> any Swift.Decoder {
        try decoder(for: TOML.Position.super)
    }

    internal func superDecoder(forKey key: Key) throws(DecodingError) -> any Swift.Decoder {
        try decoder(for: key)
    }
}
