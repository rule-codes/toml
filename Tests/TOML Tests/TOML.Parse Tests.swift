import Byte
import TOML
import Testing

@Suite
struct `TOML.Parse Tests` {
    @Test
    func `each kind of value reads as its case`() throws {
        let table = try TOML.Parse.table(
            """
            string = "a"
            integer = -17
            float = 6.5
            boolean = true
            offset = 1979-05-27T00:32:00.5-07:00
            moment = 1979-05-27 07:32
            date = 1979-05-27
            time = 07:32:00.123456789
            array = [1, "b"]
            table = { a.b = 1 }
            """
        )
        #expect(table["string"]?.string == "a")
        #expect(table["integer"]?.integer == -17)
        #expect(table["float"]?.float == 6.5)
        #expect(table["boolean"]?.boolean == true)
        #expect(table["array"]?.array == [.integer(1), .string("b")])
        #expect(table["table"]?.table == ["a": .table(["b": .integer(1)])])
        #expect(table["string"]?.integer == nil)
        #expect(table["integer"]?.string == nil)
        #expect(table["integer"]?.float == nil)
        #expect(table["integer"]?.boolean == nil)
        #expect(table["integer"]?.array == nil)
        #expect(table["integer"]?.table == nil)
        #expect(
            ["offset", "moment", "date", "time"].map { table[$0].map(Fixture.describe) } == [
                "datetime 1979-05-27T00:32:00.5-07:00",
                "datetime-local 1979-05-27T07:32:00",
                "date-local 1979-05-27",
                "time-local 07:32:00.123456789",
            ]
        )
    }

    @Test
    func `keys keep the order of the document`() throws {
        let table = try TOML.Parse.table("z = 1\n\"a b\" = 2\nm.y = 3\n[c]\n[b]\n")
        #expect(table.keys == ["z", "a b", "m", "c", "b"])
    }

    @Test
    func `the four kinds of string read their own escapes and line breaks`() throws {
        let source = #"""
            basic = "tab\t \u00e9 \U0001F600 \x41 \e"
            literal = 'C:\new'
            lines = """
            one \
                two""\"
            """
            raw = '''
            a\b''''
            """#
        let table = try TOML.Parse.table(source)
        #expect(table["basic"]?.string == "tab\t \u{e9} \u{1F600} A \u{1B}")
        #expect(table["literal"]?.string == #"C:\new"#)
        #expect(table["lines"]?.string == "one two\"\"\"\n")
        #expect(table["raw"]?.string == #"a\b'"#)
    }

    @Test
    func `integers reach both ends of 64 bits and no further`() throws {
        let table = try TOML.Parse.table("a = 9_223_372_036_854_775_807\nb = -9223372036854775808\nc = 0xFF\nd = 0o17\ne = 0b101")
        #expect(table.keys.map { table[$0]?.integer } == [.max, .min, 255, 15, 5])
        #expect(Fixture.failure("a = 9223372036854775808")?.hasPrefix("1:5 this integer") == true)
        #expect(Fixture.failure("a = 0x8000000000000000")?.hasPrefix("1:5 this integer") == true)
    }

    @Test(arguments: [
        ("a = 1\na = 2", "2:1 the key a is defined twice"),
        ("[a]\n[b]\n[a]", "3:2 the key a is defined twice"),
        ("a = 1\n[a.b]", "2:2 a is not a table that can be added to here"),
        ("a = {}\na.b = 1", "2:1 a is not a table that can be added to here"),
        ("a = 1 b", "1:7 this character may not stand here"),
        ("a = \"b", "1:7 the document ends too early"),
        ("a = \"\\", "1:7 the document ends too early"),
        ("a = \"\\q\"", "1:6 this escape sequence is not one of TOML's"),
        ("a = \"\\uD800\"", "1:6 this escape sequence is not one of TOML's"),
        ("a = 1__0", "1:5 this is not a value"),
        ("a = 1.e2", "1:5 this is not a value"),
        ("a = 2021-02-29", "1:5 this is not a date or time that exists"),
        ("a = 23:59:60", "1:5 this is not a date or time that exists"),
        ("a = 1990-12-31T23:59:60", "1:5 this is not a date or time that exists"),
        ("a = 1990-12-31T12:00:60Z", "1:5 this is not a date or time that exists"),
        ("a = [\n1\n2]", "3:1 this character may not stand here"),
        ("\r\n\"\u{e9}\" = ?", "2:8 this character may not stand here"),
    ])
    func `a refusal says why and where`(_ entry: (source: String, failure: String)) {
        #expect(Fixture.failure(entry.source) == entry.failure)
    }

    @Test
    func `bytes that are not UTF-8 are refused where they start`() {
        let error = #expect(throws: TOML.Parse.Error.self) {
            try TOML.Parse.table([0x61, 0x3D, 0x22, 0xFF, 0x22].map(Byte.init(bitPattern:)))
        }
        #expect(error?.reason == .invalidEncoding)
        #expect(error?.description == "1:4: the bytes are not UTF-8")
    }

    @Test
    func `a byte order mark at the start is passed over`() throws {
        #expect(try TOML.Parse.table("\u{FEFF}a = 1") == ["a": .integer(1)])
    }

    @Test
    func `a document may be as long as the limit and no longer`() {
        #expect(Fixture.failure("a = 1", limits: .init(bytes: 5)) == nil)
        #expect(Fixture.failure("a = 12", limits: .init(bytes: 5)) == "1:6 the document is longer than the limit")
    }

    @Test(arguments: ["a = [[]]", "a = {b = {}}", "a.b.c = 1", "[a.b]", "[[a]]", "[a]\nb = []", "a = [{}]", "a = {b.c = 1}"])
    func `tables and arrays may nest as deep as the limit and no deeper`(_ source: String) {
        #expect(Fixture.failure(source, limits: .init(depth: 2)) == nil)
        #expect(Fixture.failure(source, limits: .init(depth: 1))?.hasSuffix("nested deeper than the limit") == true)
    }

    @Test
    func `a hostile depth is refused and not followed`() {
        let depth = 1_000_000
        #expect(Fixture.failure("a = " + String(repeating: "[", count: depth), limits: .init(depth: 512)) != nil)
        #expect(Fixture.failure("a" + String(repeating: ".a", count: depth) + " = 1", limits: .init(depth: 512)) != nil)
    }
}
