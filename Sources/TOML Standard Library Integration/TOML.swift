public import Byte
public import TOML
internal import Text

extension TOML {
    public static func decode<T: Swift.Decodable>(
        _ type: T.Type = T.self,
        from bytes: some Swift::Collection<Byte>,
        limits: TOML.Limits = .init(depth: 128),
        userInfo: [CodingUserInfoKey: some Sendable] = [CodingUserInfoKey: Never]()
    ) throws(Swift.DecodingError) -> T {
        let table = try valid { () throws(TOML.Parse.Error) in try TOML.Parse.table(bytes, limits: limits) }
        do throws(Swift.DecodingError) {
            return try TOML.Value.table(table).decode(type, userInfo: userInfo)
        } catch {
            throw try TOML.Decoder.located(error) { path throws(Swift.DecodingError) in
                try valid { () throws(TOML.Parse.Error) in
                    try TOML.Parse.location(of: path, in: bytes, limits: limits)
                }
            }
        }
    }

    private static func valid<Value>(
        _ read: () throws(TOML.Parse.Error) -> Value
    ) throws(Swift.DecodingError) -> Value {
        do throws(TOML.Parse.Error) {
            return try read()
        } catch {
            throw Swift.DecodingError(
                corrupted: Swift.DecodingError.Context(
                    codingPath: [],
                    debugDescription: "The given data was not valid TOML: \(error)",
                    underlyingError: error
                )
            )
        }
    }

    public static func decode<T: Swift.Decodable>(
        _ type: T.Type = T.self,
        from text: Swift::String,
        limits: TOML.Limits = .init(depth: 128),
        userInfo: [CodingUserInfoKey: some Sendable] = [CodingUserInfoKey: Never]()
    ) throws(Swift.DecodingError) -> T {
        try decode(type, from: text.utf8.map(Byte.init(bitPattern:)), limits: limits, userInfo: userInfo)
    }

    public static func encode<T: Swift.Encodable>(
        _ value: T,
        userInfo: [CodingUserInfoKey: some Sendable] = [CodingUserInfoKey: Never]()
    ) throws(Swift.EncodingError) -> Swift::String {
        try TOML.Encoder.text(of: TOML.Table(encoding: value, userInfo: userInfo), for: value, at: [])
    }
}
