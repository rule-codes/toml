public import TOML

extension TOML.Table {
    public init<T: Swift.Encodable>(
        encoding value: T,
        userInfo: [CodingUserInfoKey: some Sendable] = [CodingUserInfoKey: Never]()
    ) throws(Swift.EncodingError) {
        let node = TOML.Encoder.Node()
        let encoder = TOML.Encoder(node: node, codingPath: [], userInfo: userInfo)
        try encoder.encoded(value)
        guard case .table(let table) = try encoder.value() else {
            throw .invalidValue(
                value,
                Swift.EncodingError.Context(codingPath: [], debugDescription: "A TOML document is a table.")
            )
        }
        self = table
    }
}
