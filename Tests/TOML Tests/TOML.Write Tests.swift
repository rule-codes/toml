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

    @Test
    func `each float reads back as itself`() throws {
        let floats: [Double] = [0, -0.0, 1, 0.1, .pi, 1e16, 1e-7, .greatestFiniteMagnitude, .leastNonzeroMagnitude, .infinity, -.infinity]
        let text = try TOML.Write.text(["a": .array(floats.map(TOML.Value.float))])
        #expect(try TOML.Parse.table(text)["a"]?.array?.map { $0.float?.bitPattern } == floats.map(\.bitPattern))
        #expect(try TOML.Write.text(["a": .float(.nan), "b": .float(-Double.nan)]) == "a = nan\nb = -nan\n")
    }

    @Test
    func `a date or an offset that TOML has no text for is refused`() throws {
        let january = try Calendar.Gregorian.Month(1)
        let late = try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(10_000), month: january, day: 1)
        #expect(throws: TOML.Write.Error.year(late.year)) { try TOML.Write.text(["a": .localDate(late)]) }
        let moment = Calendar.Gregorian.Moment(secondsSinceEpoch: 0)
        let odd = IETF.RFC.`3339`.DateTime(time: moment, offset: .offset(seconds: 30))
        #expect(throws: TOML.Write.Error.offset(.offset(seconds: 30))) { try TOML.Write.text(["a": .dateTime(odd)]) }
    }
}
