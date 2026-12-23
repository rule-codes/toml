internal import TOML

extension TOML.Encoder {
    internal struct Single {
        internal let encoder: TOML.Encoder
    }
}

extension TOML.Encoder.Single: SingleValueEncodingContainer {
    internal var codingPath: [any CodingKey] { encoder.codingPath }

    internal mutating func encodeNil() {
        encoder.setNil()
    }

    internal mutating func encode(_ value: Swift::Bool) {
        encoder.set(.boolean(value))
    }

    internal mutating func encode(_ value: Swift::String) {
        encoder.set(.string(value))
    }

    internal mutating func encode(_ value: Double) {
        encoder.set(.float(value))
    }

    internal mutating func encode(_ value: Float) {
        encoder.set(.float(TOML.Encoder.double(value)))
    }

    internal mutating func encode(_ value: Int) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: Int8) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: Int16) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: Int32) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: Int64) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: Int128) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: UInt) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: UInt8) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: UInt16) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: UInt32) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: UInt64) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode(_ value: UInt128) throws(EncodingError) {
        try encoder.integer(value)
    }

    internal mutating func encode<T: Swift.Encodable>(_ value: T) throws(EncodingError) {
        try encoder.encoded(value)
    }
}
