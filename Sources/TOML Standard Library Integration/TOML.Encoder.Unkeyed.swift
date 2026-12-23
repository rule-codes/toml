internal import TOML

extension TOML.Encoder {
    internal struct Unkeyed {
        internal let elements: TOML.Encoder.Node.Elements
        internal let encoder: TOML.Encoder
    }
}

extension TOML.Encoder.Unkeyed {
    internal func next() -> TOML.Encoder {
        let node = TOML.Encoder.Node()
        let position = TOML.Position.index(elements.nodes.count)
        elements.nodes.append(node)
        return encoder.child(node, at: position)
    }
}

extension TOML.Encoder.Unkeyed: UnkeyedEncodingContainer {
    internal var codingPath: [any CodingKey] { encoder.codingPath }

    internal var count: Int { elements.nodes.count }

    internal mutating func encodeNil() {
        next().setNil()
    }

    internal mutating func encode(_ value: Swift::Bool) {
        next().set(.boolean(value))
    }

    internal mutating func encode(_ value: Swift::String) {
        next().set(.string(value))
    }

    internal mutating func encode(_ value: Double) {
        next().set(.float(value))
    }

    internal mutating func encode(_ value: Float) {
        next().set(.float(TOML.Encoder.double(value)))
    }

    internal mutating func encode(_ value: Int) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: Int8) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: Int16) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: Int32) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: Int64) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: Int128) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: UInt) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: UInt8) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: UInt16) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: UInt32) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: UInt64) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode(_ value: UInt128) throws(EncodingError) {
        try next().integer(value)
    }

    internal mutating func encode<T: Swift.Encodable>(_ value: T) throws(EncodingError) {
        try next().encoded(value)
    }

    internal mutating func nestedContainer<Nested: CodingKey>(
        keyedBy keyType: Nested.Type
    ) -> KeyedEncodingContainer<Nested> {
        next().container(keyedBy: keyType)
    }

    internal mutating func nestedUnkeyedContainer() -> any UnkeyedEncodingContainer {
        next().unkeyedContainer()
    }

    internal mutating func superEncoder() -> any Swift.Encoder {
        next()
    }
}
