import Calendar_Gregorian
import IETF_RFC_3339
import TOML
import Testing

@Suite
struct `TOML.Write Tests` {
    @Test
    func `tables are written as sections and other values as lines`() throws {
        let table: TOML.Table = [
            "title": .string("a \"b\"\n\u{1}"),
            "list": .array([.integer(1), .table(["x": .float(1e300)])]),
            "owner": .table(["the name": .string("c"), "sub": .table([:])]),
            "item": .array([.table(["id": .integer(1)]), .table([:])]),
        ]
        #expect(
            try TOML.Write.text(table) == #"""
                title = "a \"b\"\n\u0001"
                list = [1, {x = 1e+300}]

                [owner]
                "the name" = "c"

                [owner.sub]

                [[item]]
                id = 1

                [[item]]

                """#
        )
    }

    @Test
    func `a table before a plain value is written in its line, so that the order holds`() throws {
        let table: TOML.Table = ["a": .table(["b": .integer(1)]), "c": .array([])]
        let text = try TOML.Write.text(table)
        #expect(text == "a = {b = 1}\nc = []\n")
        #expect(try TOML.Parse.table(text).keys == table.keys)
    }

    @Test(arguments: ["a = 1990-12-31T23:59:60Z\n", "a = 1990-12-31T15:59:60-08:00\n", "a = 9999-12-31T23:59:60Z\n"])
    func `a date-time that is a leap second is written back as second 60`(_ source: String) throws {
        #expect(try TOML.Write.text(try TOML.Parse.table(source)) == source)
    }

    @Test
    func `each float reads back as itself`() throws {
        let floats: [Double] = [0, -0.0, 1, 0.1, .pi, 1e16, 1e-7, .greatestFiniteMagnitude, .leastNonzeroMagnitude, .infinity, -.infinity]
        let text = try TOML.Write.text(["a": .array(TOML.Array(floats.map(TOML.Value.float)))])
        #expect(try TOML.Parse.table(text)["a"]?.array?.map { $0.float?.bitPattern } == floats.map(\.bitPattern))
        #expect(try TOML.Write.text(["a": .float(.nan), "b": .float(-Double.nan)]) == "a = nan\nb = -nan\n")
    }

    @Test
    func `a date that TOML has no text for is refused`() throws {
        let january = try Calendar.Gregorian.Month(1)
        let late = try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(10_000), month: january, day: 1)
        #expect(throws: TOML.Write.Error.year(late.year)) { try TOML.Write.text(["a": .localDate(late)]) }
    }

    @Test
    func `sections keep the order of their keys at every level`() throws {
        let table: TOML.Table = [
            "x": .integer(1),
            "a": .table(["b": .table(["k": .integer(1)]), "c": .array([.table(["k": .integer(2)]), .table(["k": .integer(3)])])]),
            "d": .table(["e": .array([.table([:]), .integer(4)])]),
        ]
        let text = """
            x = 1

            [a]

            [a.b]
            k = 1

            [[a.c]]
            k = 2

            [[a.c]]
            k = 3

            [d]
            e = [{}, 4]

            """
        #expect(try TOML.Write.text(table) == text)
        #expect(try TOML.Parse.table(text) == table)
    }

    @Test
    func `each character a string may not hold is escaped, and a key is quoted where it must be`() throws {
        let table: TOML.Table = [
            "": .string("\u{0}\u{F}\u{10}\u{1F} \u{7E}\u{7F}\u{80}"),
            "a-B_9": .string("\t\r\n\\\""),
            "\u{e9}.x": .array([.boolean(true), .boolean(false), .array([]), .table([:])]),
        ]
        let text = #"""
            "" = "\u0000\u000F\u0010\u001F ~\u007F\#u{80}"
            a-B_9 = "\t\r\n\\\""
            "\#u{e9}.x" = [true, false, [], {}]

            """#
        #expect(try TOML.Write.text(table) == text)
        #expect(try TOML.Parse.table(text) == table)
    }
}
