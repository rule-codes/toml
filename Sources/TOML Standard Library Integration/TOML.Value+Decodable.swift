public import TOML

extension TOML.Value {
    public func decode<T: Swift.Decodable>(
        _ type: T.Type = T.self,
        userInfo: [CodingUserInfoKey: some Sendable] = [CodingUserInfoKey: Never]()
    ) throws(Swift.DecodingError) -> T {
        try TOML.Decoder(value: self, codingPath: [], userInfo: userInfo).decoded(type)
    }
}
