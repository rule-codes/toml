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
}
