internal import TOML

extension TOML.Encoder {
    internal struct Keyed<Key: CodingKey> {
        internal let members: TOML.Encoder.Node.Members
        internal let encoder: TOML.Encoder
    }
}

extension TOML.Encoder.Keyed {
    internal func encoder(for key: some CodingKey) -> TOML.Encoder {
        encoder.child(members.node(for: TOML.Key(key.stringValue)), at: key)
    }
}

extension TOML.Encoder.Keyed: KeyedEncodingContainerProtocol {
    internal var codingPath: [any CodingKey] { encoder.codingPath }

    internal mutating func encodeNil(forKey key: Key) {
        encoder(for: key).setNil()
    }

    internal mutating func encode(_ value: Swift::Bool, forKey key: Key) {
        encoder(for: key).set(.boolean(value))
    }

    internal mutating func encode(_ value: Swift::String, forKey key: Key) {
        encoder(for: key).set(.string(value))
    }

    internal mutating func encode(_ value: Double, forKey key: Key) {
        encoder(for: key).set(.float(value))
    }

    internal mutating func encode(_ value: Float, forKey key: Key) {
        encoder(for: key).set(.float(TOML.Encoder.double(value)))
    }

    internal mutating func encode(_ value: Int, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: Int8, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: Int16, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: Int32, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: Int64, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: Int128, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: UInt, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: UInt8, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: UInt16, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: UInt32, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: UInt64, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode(_ value: UInt128, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).integer(value)
    }

    internal mutating func encode<T: Swift.Encodable>(_ value: T, forKey key: Key) throws(EncodingError) {
        try encoder(for: key).encoded(value)
    }

    internal mutating func nestedContainer<Nested: CodingKey>(
        keyedBy keyType: Nested.Type,
        forKey key: Key
    ) -> KeyedEncodingContainer<Nested> {
        encoder(for: key).container(keyedBy: keyType)
    }

    internal mutating func nestedUnkeyedContainer(forKey key: Key) -> any UnkeyedEncodingContainer {
        encoder(for: key).unkeyedContainer()
    }

    internal mutating func superEncoder() -> any Swift.Encoder {
        encoder(for: TOML.Position.super)
    }

    internal mutating func superEncoder(forKey key: Key) -> any Swift.Encoder {
        encoder(for: key)
    }
}
