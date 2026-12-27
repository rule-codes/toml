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

private enum Name: String, CodingKey {
    case bool, string, double, float
    case int, int8, int16, int32, int64, int128
    case uint, uint8, uint16, uint32, uint64, uint128
    case absent, list, parent
}

private struct Keyed: Decodable {
    let read: [String]

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Name.self)
        #expect(container.contains(.bool))
        #expect(!container.contains(.absent))
        #expect(try !container.decodeNil(forKey: .bool))
        var read: [String] = []
        read.append("\(try container.decode(Bool.self, forKey: .bool))")
        read.append(try container.decode(String.self, forKey: .string))
        read.append("\(try container.decode(Double.self, forKey: .double))")
        read.append("\(try container.decode(Float.self, forKey: .float))")
        read.append("\(try container.decode(Int.self, forKey: .int))")
        read.append("\(try container.decode(Int8.self, forKey: .int8))")
        read.append("\(try container.decode(Int16.self, forKey: .int16))")
        read.append("\(try container.decode(Int32.self, forKey: .int32))")
        read.append("\(try container.decode(Int64.self, forKey: .int64))")
        read.append("\(try container.decode(Int128.self, forKey: .int128))")
        read.append("\(try container.decode(UInt.self, forKey: .uint))")
        read.append("\(try container.decode(UInt8.self, forKey: .uint8))")
        read.append("\(try container.decode(UInt16.self, forKey: .uint16))")
        read.append("\(try container.decode(UInt32.self, forKey: .uint32))")
        read.append("\(try container.decode(UInt64.self, forKey: .uint64))")
        read.append("\(try container.decode(UInt128.self, forKey: .uint128))")
        let parent = try container.superDecoder(forKey: .parent).singleValueContainer()
        #expect(parent.codingPath.map(\.stringValue) == ["parent"])
        read.append("\(try parent.decode(Int.self))")
        self.read = read
    }
}

private struct Unkeyed: Decodable {
    let read: [String]

    init(from decoder: any Decoder) throws {
        let keyed = try decoder.container(keyedBy: Name.self)
        var container = try keyed.nestedUnkeyedContainer(forKey: .list)
        #expect(container.codingPath.map(\.stringValue) == ["list"])
        #expect(container.count == 18)
        #expect(try !container.decodeNil())
        var read: [String] = []
        read.append("\(try container.decode(Bool.self))")
        read.append(try container.decode(String.self))
        read.append("\(try container.decode(Double.self))")
        read.append("\(try container.decode(Float.self))")
        read.append("\(try container.decode(Int.self))")
        read.append("\(try container.decode(Int8.self))")
        read.append("\(try container.decode(Int16.self))")
        read.append("\(try container.decode(Int32.self))")
        read.append("\(try container.decode(Int64.self))")
        read.append("\(try container.decode(Int128.self))")
        read.append("\(try container.decode(UInt.self))")
        read.append("\(try container.decode(UInt8.self))")
        read.append("\(try container.decode(UInt16.self))")
        read.append("\(try container.decode(UInt32.self))")
        read.append("\(try container.decode(UInt64.self))")
        read.append("\(try container.decode(UInt128.self))")
        var nested = try container.nestedUnkeyedContainer()
        read.append("\(try nested.decode(Int.self))")
        let parent = try container.superDecoder().singleValueContainer()
        read.append("\(try parent.decode(Int.self))")
        #expect(container.isAtEnd)
        self.read = read
    }
}

private struct Numbers: Decodable {
    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        #expect(container.codingPath.map(\.stringValue) == ["a"])
        #expect(!container.decodeNil())
        #expect(try container.decode(Double.self) == 7)
        #expect(try container.decode(Float.self) == 7)
        #expect(try container.decode(Int.self) == 7)
        #expect(try container.decode(Int8.self) == 7)
        #expect(try container.decode(Int16.self) == 7)
        #expect(try container.decode(Int32.self) == 7)
        #expect(try container.decode(Int64.self) == 7)
        #expect(try container.decode(Int128.self) == 7)
        #expect(try container.decode(UInt.self) == 7)
        #expect(try container.decode(UInt8.self) == 7)
        #expect(try container.decode(UInt16.self) == 7)
        #expect(try container.decode(UInt32.self) == 7)
        #expect(try container.decode(UInt64.self) == 7)
        #expect(try container.decode(UInt128.self) == 7)
    }
}

private struct Parent: Decodable {
    let value: Int

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Name.self)
        value = try container.superDecoder().singleValueContainer().decode(Int.self)
        #expect(try container.decode(Flag.self, forKey: .bool).value)
    }
}

private struct Flag: Decodable {
    let value: Bool

    init(from decoder: any Decoder) throws {
        value = try decoder.singleValueContainer().decode(Bool.self)
    }
}

private struct Paths: Decodable {
    init(from decoder: any Decoder) throws {
        let key = try #require(decoder.codingPath.last)
        let kind = type(of: key)
        #expect(kind.init(stringValue: "b")?.stringValue == "b")
        #expect(kind.init(stringValue: "b")?.intValue == nil)
        #expect(kind.init(intValue: 3)?.stringValue == "3")
        #expect(kind.init(intValue: 3)?.intValue == 3)
    }
}

private let expected = [
    "true", "s", "1.5", "2.5", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12",
]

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

    @Test
    func `a keyed container reads each primitive and a parent under its key`() throws {
        let text =
            "bool = true\nstring = \"s\"\ndouble = 1.5\nfloat = 2.5\nint = 1\nint8 = 2\nint16 = 3\nint32 = 4\nint64 = 5\nint128 = 6\nuint = 7\nuint8 = 8\nuint16 = 9\nuint32 = 10\nuint64 = 11\nuint128 = 12\nparent = 13\n"
        #expect(try TOML.decode(Keyed.self, from: text).read == expected + ["13"])
    }

    @Test
    func `an unkeyed container reads each primitive, an array and a parent`() throws {
        let text = "list = [true, \"s\", 1.5, 2.5, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, [13], 14]\n"
        #expect(try TOML.decode(Unkeyed.self, from: text).read == expected + ["13", "14"])
    }

    @Test
    func `a single value container reads an integer as each number`() throws {
        #expect(try TOML.decode([String: Numbers].self, from: "a = 7").keys.sorted() == ["a"])
    }

    @Test
    func `a parent without a key of its own is read under super`() throws {
        #expect(try TOML.decode(Parent.self, from: "super = 1\nbool = true\n").value == 1)
    }

    @Test
    func `a key of a coding path can be made again from its text or index`() throws {
        #expect(try TOML.decode([String: [Paths]].self, from: "a = [1]")["a"]?.count == 1)
    }
}
