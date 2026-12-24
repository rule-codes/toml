import TOML
import Testing

@Suite
struct `TOML.Parse Depth Tests` {
    private static let depth = 100_000

    @Test(arguments: [("[", "]"), ("{a = ", "}"), ("[{a = ", "}]")])
    func `deeply nested values are read, compared and freed`(_ brackets: (open: String, close: String)) throws {
        let opening = String(repeating: brackets.open, count: Self.depth)
        let closing = String(repeating: brackets.close, count: Self.depth)
        let source = "a = " + opening + "1" + closing
        let table = try TOML.Parse.table(source)
        let again = try TOML.Parse.table(source)
        #expect(table == again)
        #expect(table.hashValue == again.hashValue)
        #expect(table != (try TOML.Parse.table("a = " + opening + "2" + closing)))
        _ = try TOML.Parse.source(source)
    }

    @Test
    func `deeply nested arrays are written and read back`() throws {
        let source = "a = " + String(repeating: "[", count: Self.depth) + String(repeating: "]", count: Self.depth) + "\n"
        #expect(try TOML.Write.text(try TOML.Parse.table(source)) == source)
    }

    @Test
    func `deeply nested headers and dotted keys are read and freed`() throws {
        let path = Array(repeating: "a", count: Self.depth).joined(separator: ".")
        for source in ["[\(path)]\nb = 1\n", "\(path) = 1\n", "[[\(path)]]\nb = 1\n"] {
            #expect(try TOML.Parse.table(source).keys == ["a"])
            _ = try TOML.Parse.source(source)
        }
    }

    @Test
    func `a limit that the caller chose refuses a deeper document`() {
        let source = "a = " + String(repeating: "[", count: 600) + String(repeating: "]", count: 600)
        #expect(Fixture.failure(source, limits: .init(depth: 512))?.hasSuffix("nested deeper than the limit") == true)
        #expect(Fixture.failure(source, limits: .init(depth: 600)) == nil)
    }
}
