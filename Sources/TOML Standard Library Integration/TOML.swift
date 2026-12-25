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
        let table: TOML.Table
        do throws(TOML.Parse.Error) {
            table = try TOML.Parse.table(bytes, limits: limits)
        } catch {
            throw .dataCorrupted(
                Swift.DecodingError.Context(
                    codingPath: [],
                    debugDescription: "The given data was not valid TOML: \(error)",
                    underlyingError: error
                )
            )
        }
        do throws(Swift.DecodingError) {
            return try TOML.Value.table(table).decode(type, userInfo: userInfo)
        } catch {
            throw TOML.Decoder.located(error) { TOML.Parse.location(of: $0, in: bytes, limits: limits) }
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
        let table = try TOML.Table(encoding: value, userInfo: userInfo)
        do throws(TOML.Write.Error) {
            return try TOML.Write.text(table)
        } catch {
            throw .invalidValue(
                value,
                Swift.EncodingError.Context(
                    codingPath: [],
                    debugDescription: "TOML has no text for a value of the document: \(error)",
                    underlyingError: error
                )
            )
        }
    }
}
