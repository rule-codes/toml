public import TOML

extension TOML.Table {
    public init<T: Swift.Encodable>(
        encoding value: T,
        userInfo: [CodingUserInfoKey: any Sendable] = [:]
    ) throws(Swift.EncodingError) {
        let node = TOML.Encoder.Node()
        try TOML.Encoder(node: node, codingPath: [], userInfo: userInfo).encoded(value)
        guard case .table(let table) = try node.value(at: []) else {
            throw .invalidValue(
                value,
                Swift.EncodingError.Context(codingPath: [], debugDescription: "A TOML document is a table.")
            )
        }
        self = table
    }
}
