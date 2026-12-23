internal import Cardinal
public import TOML
internal import Time

extension TOML.Time: Codable {
    private enum CodingKeys: String, CodingKey {
        case hour
        case minute
        case second
        case millisecond
        case microsecond
        case nanosecond
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        func component<Component>(
            _ key: CodingKeys,
            _ make: (Cardinal) throws -> Component
        ) throws -> Component {
            let number = try container.decode(Int.self, forKey: key)
            do throws(any Swift::Error) {
                return try make(Cardinal(number))
            } catch {
                throw DecodingError.dataCorrupted(
                    DecodingError.Context(
                        codingPath: container.codingPath + [key],
                        debugDescription: "\(number) is not a \(key.stringValue).",
                        underlyingError: error
                    )
                )
            }
        }
        self.init(
            hour: try component(.hour) { try Time::Time.Day.Hour($0) },
            minute: try component(.minute) { try Time::Time.Hour.Minute($0) },
            second: try component(.second) { try Time::Time.Minute.Second($0) },
            millisecond: try component(.millisecond) { try Time::Time.Second.Millisecond($0) },
            microsecond: try component(.microsecond) { try Time::Time.Millisecond.Microsecond($0) },
            nanosecond: try component(.nanosecond) { try Time::Time.Microsecond.Nanosecond($0) }
        )
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(hour.value, forKey: .hour)
        try container.encode(minute.value, forKey: .minute)
        try container.encode(second.value, forKey: .second)
        try container.encode(millisecond.value, forKey: .millisecond)
        try container.encode(microsecond.value, forKey: .microsecond)
        try container.encode(nanosecond.value, forKey: .nanosecond)
    }
}
