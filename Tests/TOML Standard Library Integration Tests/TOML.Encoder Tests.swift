import Calendar
import Calendar_Gregorian
import IETF_RFC_3339
import IETF_RFC_3339_Standard_Library_Integration
import TOML
import TOML_Standard_Library_Integration
import Testing

private class Animal: Codable {
    let legs: Int

    init(legs: Int) {
        self.legs = legs
    }
}

private final class Dog: Animal {
    let name: String

    enum Keys: String, CodingKey { case name }

    init(name: String) {
        self.name = name
        super.init(legs: 4)
    }

    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Keys.self)
        name = try container.decode(String.self, forKey: .name)
        try super.init(from: container.superDecoder())
    }

    override func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: Keys.self)
        try container.encode(name, forKey: .name)
        try super.encode(to: container.superEncoder())
    }
}

private struct Nested: Codable, Equatable {
    let pair: [Int]
    let word: String

    enum Keys: String, CodingKey { case outer, rows }
    enum Inner: String, CodingKey { case pair, word }

    init(pair: [Int], word: String) {
        self.pair = pair
        self.word = word
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: Keys.self)
        let inner = try container.nestedContainer(keyedBy: Inner.self, forKey: .outer)
        var values = try inner.nestedUnkeyedContainer(forKey: .pair)
        var pair: [Int] = []
        while !values.isAtEnd { pair.append(try values.decode(Int.self)) }
        self.pair = pair
        var rows = try container.nestedUnkeyedContainer(forKey: .rows)
        let row = try rows.nestedContainer(keyedBy: Inner.self)
        word = try row.decode(String.self, forKey: .word)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: Keys.self)
        var inner = container.nestedContainer(keyedBy: Inner.self, forKey: .outer)
        var values = inner.nestedUnkeyedContainer(forKey: .pair)
        for value in pair { try values.encode(value) }
        var rows = container.nestedUnkeyedContainer(forKey: .rows)
        var row = rows.nestedContainer(keyedBy: Inner.self)
        try row.encode(word, forKey: .word)
    }
}

private struct Ordered: Codable {
    struct Item: Codable {
        let id: Int
    }

    let owner: Item
    let items: [Item]
    let title: String
    let missing: String?
}

private enum Name: String, CodingKey {
    case bool, string, double, float
    case int, int8, int16, int32, int64, int128
    case uint, uint8, uint16, uint32, uint64, uint128
    case nothing, list, parent
}

private struct Primitives: Encodable {
    let write: @Sendable (inout any SingleValueEncodingContainer) throws -> Void

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        #expect(container.codingPath.map(\.stringValue).first == "a")
        try write(&container)
    }

    static let all: [Primitives] = [
        .init { try $0.encode(true) },
        .init { try $0.encode("s") },
        .init { try $0.encode(1.5 as Double) },
        .init { try $0.encode(2.5 as Float) },
        .init { try $0.encode(1 as Int) },
        .init { try $0.encode(2 as Int8) },
        .init { try $0.encode(3 as Int16) },
        .init { try $0.encode(4 as Int32) },
        .init { try $0.encode(5 as Int64) },
        .init { try $0.encode(6 as Int128) },
        .init { try $0.encode(7 as UInt) },
        .init { try $0.encode(8 as UInt8) },
        .init { try $0.encode(9 as UInt16) },
        .init { try $0.encode(10 as UInt32) },
        .init { try $0.encode(11 as UInt64) },
        .init { try $0.encode(12 as UInt128) },
    ]
}

private let primitives: [TOML.Value] =
    [.boolean(true), .string("s"), .float(1.5), .float(2.5)] + (1...12).map { .integer($0) }

private struct Keys: Encodable {
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: Name.self)
        #expect(container.codingPath.isEmpty)
        try container.encode(true, forKey: .bool)
        try container.encode("s", forKey: .string)
        try container.encode(1.5 as Double, forKey: .double)
        try container.encode(2.5 as Float, forKey: .float)
        try container.encode(1 as Int, forKey: .int)
        try container.encode(2 as Int8, forKey: .int8)
        try container.encode(3 as Int16, forKey: .int16)
        try container.encode(4 as Int32, forKey: .int32)
        try container.encode(5 as Int64, forKey: .int64)
        try container.encode(6 as Int128, forKey: .int128)
        try container.encode(7 as UInt, forKey: .uint)
        try container.encode(8 as UInt8, forKey: .uint8)
        try container.encode(9 as UInt16, forKey: .uint16)
        try container.encode(10 as UInt32, forKey: .uint32)
        try container.encode(11 as UInt64, forKey: .uint64)
        try container.encode(12 as UInt128, forKey: .uint128)
        try container.encodeNil(forKey: .nothing)
        var parent = container.superEncoder(forKey: .parent).singleValueContainer()
        try parent.encode(13 as Int)
    }
}

private struct Elements: Encodable {
    func encode(to encoder: any Encoder) throws {
        var keyed = encoder.container(keyedBy: Name.self)
        var container = keyed.nestedUnkeyedContainer(forKey: .list)
        #expect(container.codingPath.map(\.stringValue) == ["list"])
        #expect(container.count == 0)
        try container.encode(true)
        try container.encode("s")
        try container.encode(1.5 as Double)
        try container.encode(2.5 as Float)
        try container.encode(1 as Int)
        try container.encode(2 as Int8)
        try container.encode(3 as Int16)
        try container.encode(4 as Int32)
        try container.encode(5 as Int64)
        try container.encode(6 as Int128)
        try container.encode(7 as UInt)
        try container.encode(8 as UInt8)
        try container.encode(9 as UInt16)
        try container.encode(10 as UInt32)
        try container.encode(11 as UInt64)
        try container.encode(12 as UInt128)
        #expect(container.count == 16)
        var nested = container.nestedUnkeyedContainer()
        try nested.encode(13 as Int)
        var parent = container.superEncoder().singleValueContainer()
        try parent.encode(14 as Int)
    }
}

private struct Gap: Encodable {
    func encode(to encoder: any Encoder) throws {
        var keyed = encoder.container(keyedBy: Name.self)
        var container = keyed.nestedUnkeyedContainer(forKey: .list)
        try container.encodeNil()
    }
}

private struct Refusal: Swift.Error, Equatable {}

private struct Written: Encodable {
    let write: @Sendable (any Encoder) throws -> Void

    func encode(to encoder: any Encoder) throws { try write(encoder) }
}

private func complaint(_ value: some Encodable) -> EncodingError.Context? {
    do throws(EncodingError) {
        _ = try TOML.encode(value)
        return nil
    } catch {
        switch error {
        case .invalidValue(_, let context): return context
        @unknown default: return nil
        }
    }
}

@Suite
struct `TOML.Encoder Tests` {
    private static func path<T: Encodable>(refusing value: T) -> [String]? {
        do throws(EncodingError) {
            _ = try TOML.encode(value)
            return nil
        } catch {
            switch error {
            case .invalidValue(_, let context): return context.codingPath.map(\.stringValue)
            @unknown default: return nil
            }
        }
    }

    @Test
    func `nested containers and single values read back as they were written`() throws {
        let value = Nested(pair: [1, 2], word: "w")
        let text = try TOML.encode(value)
        #expect(try TOML.decode(Nested.self, from: text) == value)
        #expect(try TOML.decode([String: Int8?].self, from: TOML.encode(["a": Int8?.some(1), "b": nil])) == ["a": 1])
    }

    @Test
    func `a superclass is written under the key super and read from it`() throws {
        let text = try TOML.encode(Dog(name: "Rex"))
        #expect(text == "name = \"Rex\"\n\n[super]\nlegs = 4\n")
        let dog = try TOML.decode(Dog.self, from: text)
        #expect(dog.name == "Rex")
        #expect(dog.legs == 4)
    }

    @Test
    func `tables stand after the plain values, arrays of tables in their own form, and nil is left out`() throws {
        let value = Ordered(owner: .init(id: 1), items: [.init(id: 2), .init(id: 3)], title: "t", missing: nil)
        #expect(
            try TOML.encode(value) == """
                title = "t"

                [owner]
                id = 1

                [[items]]
                id = 2

                [[items]]
                id = 3

                """
        )
    }

    @Test
    func `the four dates and times are written as TOML's own and read back`() throws {
        struct Moments: Codable, Equatable {
            let offset: IETF.RFC.`3339`.DateTime
            let local: Calendar.Gregorian.Moment
            let date: Calendar.Gregorian.Date
            let times: [TOML.Time]
        }
        let text = "offset = 1979-05-27T07:32:00+01:30\nlocal = 1979-05-27T07:32:00\ndate = 1979-05-27\ntimes = [07:32:00]\n"
        let value = try TOML.decode(Moments.self, from: text)
        #expect(try TOML.encode(value) == text)
        #expect(try TOML.decode(Moments.self, from: TOML.encode(value)) == value)
    }

    @Test
    func `a value that TOML cannot hold is an EncodingError at its coding path`() throws {
        #expect(Self.path(refusing: ["a": UInt64.max]) == ["a"])
        #expect(Self.path(refusing: ["a": [1, nil]]) == ["a", "1"])
        #expect(Self.path(refusing: [1]) == [])
        #expect(Self.path(refusing: 1) == [])
        let january = try Calendar.Gregorian.Month(1)
        let late = try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(10_000), month: january, day: 1)
        #expect(Self.path(refusing: ["a": late]) == ["a"])
    }

    @Test
    func `floats that are not finite are held`() throws {
        let value = try TOML.decode([String: Double].self, from: TOML.encode(["a": Double.infinity, "b": .nan]))
        #expect(value["a"] == .infinity)
        #expect(value["b"]?.isNaN == true)
    }

    @Test
    func `a single precision float is written in its shortest form and reads back`() throws {
        let text = try TOML.encode(["a": Float(0.1)])
        #expect(text == "a = 0.1\n")
        #expect(try TOML.decode([String: Float].self, from: text) == ["a": 0.1])
    }

    @Test
    func `a table is made from a value`() throws {
        let table = try TOML.Table(encoding: ["a": 1])
        #expect(table == ["a": .integer(1)])
    }

    @Test
    func `a single value container writes each primitive`() throws {
        let table = try TOML.Table(encoding: ["a": Primitives.all])
        #expect(table == ["a": .array(TOML.Array(primitives))])
    }

    @Test
    func `a keyed container writes each primitive, leaves nil out and writes a parent under its key`() throws {
        let table = try TOML.Table(encoding: Keys())
        let names = [
            "bool", "string", "double", "float", "int", "int8", "int16", "int32", "int64", "int128",
            "uint", "uint8", "uint16", "uint32", "uint64", "uint128",
        ]
        #expect(table.keys.map(\.text) == names + ["parent"])
        #expect(names.map { table[TOML.Key($0)] } == primitives.map { $0 })
        #expect(table["parent"] == .integer(13))
    }

    @Test
    func `an unkeyed container writes each primitive, an array and a parent`() throws {
        let table = try TOML.Table(encoding: Elements())
        let tail: [TOML.Value] = [.array([.integer(13)]), .integer(14)]
        #expect(table == ["list": .array(TOML.Array(primitives + tail))])
    }

    @Test
    func `an unkeyed container cannot hold nil`() {
        #expect(throws: EncodingError.self) { try TOML.Table(encoding: Gap()) }
    }

    @Test
    func `a container asked for again goes on where it was`() throws {
        let value = Written { encoder in
            var first = encoder.container(keyedBy: Name.self)
            try first.encode(1, forKey: .int)
            var second = encoder.container(keyedBy: Name.self)
            try second.encode(2, forKey: .uint)
            try second.encode(3, forKey: .int)
            var list = second.nestedUnkeyedContainer(forKey: .list)
            try list.encode(4)
            var rest = second.nestedUnkeyedContainer(forKey: .list)
            try rest.encode(5)
        }
        #expect(try TOML.encode(value) == "int = 3\nuint = 2\nlist = [4, 5]\n")
    }

    @Test
    func `a key set to nil after a value goes, and a nested container knows its path`() throws {
        let value = Written { encoder in
            var container = encoder.container(keyedBy: Name.self)
            #expect(container.codingPath.map(\.stringValue) == ["a"])
            try container.encode(1, forKey: .int)
            try container.encode(2, forKey: .uint)
            try container.encodeNil(forKey: .int)
        }
        #expect(try TOML.encode(["a": value]) == "[a]\nuint = 2\n")
    }

    @Test
    func `a value that writes nothing is an empty table`() throws {
        #expect(try TOML.encode(Written { _ in }).isEmpty)
        #expect(try TOML.encode(["a": Written { _ in }]) == "[a]\n")
    }

    @Test
    func `single precision floats that are not finite are held`() throws {
        #expect(try TOML.encode(["a": [Float.infinity, -.infinity, .nan]]) == "a = [inf, -inf, nan]\n")
    }

    @Test
    func `tables stand last and an empty array in its line`() throws {
        let value = Written { encoder in
            var container = encoder.container(keyedBy: Name.self)
            _ = container.nestedUnkeyedContainer(forKey: .list)
            try container.encode(["x": 1], forKey: .parent)
            try container.encode(1, forKey: .int)
        }
        #expect(try TOML.encode(value) == "list = []\nint = 1\n\n[parent]\nx = 1\n")
    }

    @Test
    func `an error says what TOML cannot hold`() throws {
        #expect(complaint(["a": UInt64.max])?.debugDescription == "A TOML integer has 64 bits and a sign: 18446744073709551615 does not fit.")
        #expect(complaint(["a": Int64.max]) == nil)
        #expect(complaint(["a": [Int?.none]])?.debugDescription == "A TOML array cannot hold nil.")
        #expect(complaint(1)?.debugDescription == "A TOML document is a table.")
        let refused = complaint(["a": Written { _ in throw Refusal() }])
        #expect(refused?.codingPath.map(\.stringValue) == ["a"])
        #expect(refused?.underlyingError as? Refusal == Refusal())
        #expect(refused?.debugDescription == "Written threw an error that was not an EncodingError; it is preserved as the underlying error.")
        let late = try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(10_000), month: Calendar.Gregorian.Month(1), day: 1)
        #expect(complaint(["a": late])?.debugDescription.hasPrefix("TOML has no text for this value: ") == true)
        #expect(complaint(["a": late])?.underlyingError as? TOML.Write.Error == .year(late.year))
    }
}
