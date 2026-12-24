import Calendar
import Calendar_Gregorian
import IETF_RFC_3339
import IETF_RFC_3339_Standard_Library_Integration
import TOML
import TOML_Standard_Library_Integration
import Testing
import Text

private let example = """
    # This is a TOML document

    title = "TOML Example"

    [owner]
    name = "Tom Preston-Werner"
    dob = 1979-05-27T07:32:00-08:00

    [database]
    enabled = true
    ports = [ 8000, 8001, 8002 ]
    data = [ ["delta", "phi"], [3.14] ]
    temp_targets = { cpu = 79.5, case = 72.0 }

    [servers]

    [servers.alpha]
    ip = "10.0.0.1"
    role = "frontend"

    [servers.beta]
    ip = "10.0.0.2"
    role = "backend"
    """

private enum Datum: Codable, Equatable {
    case name(String)
    case number(Double)

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        do throws(any Swift.Error) {
            self = .name(try container.decode(String.self))
        } catch {
            self = .number(try container.decode(Double.self))
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .name(let name): try container.encode(name)
        case .number(let number): try container.encode(number)
        }
    }
}

private struct Example: Codable, Equatable {
    struct Owner: Codable, Equatable {
        let name: String
        let dob: IETF.RFC.`3339`.DateTime
    }

    struct Database: Codable, Equatable {
        let enabled: Bool
        let ports: [UInt16]
        let data: [[Datum]]
        let targets: [String: Double]

        enum CodingKeys: String, CodingKey {
            case enabled, ports, data
            case targets = "temp_targets"
        }
    }

    struct Server: Codable, Equatable {
        let ip: String
        let role: String
    }

    let title: String
    let owner: Owner
    let database: Database
    let servers: [String: Server]
}

private struct Ports: Decodable {
    struct Server: Decodable {
        let port: UInt8
    }

    let server: [Server]
}

private struct Unit: Decodable {
    static let key = CodingUserInfoKey(rawValue: "unit")

    let text: String

    init(from decoder: any Decoder) throws {
        let number = try decoder.singleValueContainer().decode(Int.self)
        let unit = Unit.key.flatMap { decoder.userInfo[$0] as? String } ?? ""
        text = "\(number)\(unit)"
    }
}

private struct Failure: Equatable {
    let path: [String]
    let place: String?

    init(path: [String], place: String?) {
        self.path = path
        self.place = place
    }

    init(_ error: DecodingError) {
        let context: DecodingError.Context? =
            switch error {
            case .typeMismatch(_, let context), .valueNotFound(_, let context), .keyNotFound(_, let context): context
            case .dataCorrupted(let context): context
            @unknown default: nil
            }
        let location =
            (context?.underlyingError as? TOML.Decode.Error)?.location
            ?? (context?.underlyingError as? TOML.Parse.Error)?.location
        path = context?.codingPath.map(\.stringValue) ?? []
        place = location?.description
    }

    static func of<T: Decodable>(_ type: T.Type, _ text: String) -> Failure? {
        do throws(DecodingError) {
            _ = try TOML.decode(type, from: text)
            return nil
        } catch {
            return Failure(error)
        }
    }
}

@Suite
struct `TOML.Decoder Tests` {
    @Test
    func `the example document of toml.io is read into a type and reads back from its own text`() throws {
        let value = try TOML.decode(Example.self, from: example)
        #expect(value.owner.name == "Tom Preston-Werner")
        #expect(try value.owner.dob.offset == .init(seconds: -8 * 3600))
        #expect(value.database.ports == [8000, 8001, 8002])
        #expect(value.database.data == [[.name("delta"), .name("phi")], [.number(3.14)]])
        #expect(value.database.targets == ["cpu": 79.5, "case": 72.0])
        #expect(value.servers["beta"] == Example.Server(ip: "10.0.0.2", role: "backend"))
        #expect(try TOML.decode(Example.self, from: TOML.encode(value)) == value)
    }

    @Test
    func `the four dates and times are read as their own types and never from a string`() throws {
        struct Moments: Decodable {
            let offset: IETF.RFC.`3339`.DateTime
            let local: Calendar.Gregorian.Moment
            let date: Calendar.Gregorian.Date
            let time: TOML.Time
        }
        let value = try TOML.decode(
            Moments.self,
            from: "offset = 1979-05-27T07:32:00Z\nlocal = 1979-05-27T07:32:00.5\ndate = 1979-05-27\ntime = 07:32:00\n"
        )
        #expect(value.offset.time.date == value.date)
        #expect(value.local.date == value.date)
        #expect(value.time.hour == value.offset.time.hour)
        struct Offset: Decodable {
            let offset: IETF.RFC.`3339`.DateTime
        }
        #expect(Failure.of(Offset.self, "offset = \"1979-05-27T07:32:00Z\"") == Failure(path: ["offset"], place: "1:10"))
        #expect(Failure.of(Offset.self, "offset = 1979-05-27T07:32:00") != nil)
    }

    @Test
    func `an integer outside the range of its type is an error at its place`() {
        let text = "[[server]]\nport = 80\n\n[[server]]\nport = 256\n"
        #expect(Failure.of(Ports.self, text) == Failure(path: ["server", "1", "port"], place: "5:8"))
        #expect(Failure.of([String: UInt].self, "a = -1") == Failure(path: ["a"], place: "1:5"))
        #expect(Failure.of([String: Int].self, "a = 1.0") == Failure(path: ["a"], place: "1:5"))
    }

    @Test
    func `a float takes an integer it holds exactly`() throws {
        #expect(try TOML.decode([String: Double].self, from: "a = 5") == ["a": 5])
        #expect(Failure.of([String: Float].self, "a = 16777217") == Failure(path: ["a"], place: "1:5"))
        #expect(Failure.of([String: Float].self, "a = 1e300") == Failure(path: ["a"], place: "1:5"))
    }

    @Test
    func `an error names its coding path with line and column`() {
        #expect(
            Failure.of([String: [Int]].self, "a = [\n  1,\n  \"2\",\n]\n")
                == Failure(path: ["a", "1"], place: "3:3")
        )
        #expect(
            Failure.of([String: [String: [String: Int]]].self, "a.b = { c = true }")
                == Failure(path: ["a", "b", "c"], place: "1:13")
        )
        #expect(Failure.of(Ports.self, "\n[[server]]\n") == Failure(path: ["server", "0"], place: "2:1"))
        #expect(Failure.of(Ports.self, "") == Failure(path: [], place: "1:1"))
        #expect(Failure.of(Ports.self, "a = 1\nb = \n") == Failure(path: [], place: "2:5"))
    }

    @Test
    func `what the caller says reaches the type that reads itself`() throws {
        let key = try #require(Unit.key)
        let value = try TOML.decode([String: Unit].self, from: "a = 3", userInfo: [key: "ms"])
        #expect(value["a"]?.text == "3ms")
    }

    @Test
    func `a value of a table is read on its own`() throws {
        let value = try #require(try TOML.Parse.table("a = [1, 2]")["a"])
        #expect(try value.decode([Int].self) == [1, 2])
    }
}
