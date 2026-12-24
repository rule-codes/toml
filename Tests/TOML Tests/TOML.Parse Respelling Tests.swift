import TOML
import Testing

@Suite
struct `TOML.Parse Respelling Tests` {
    private static func camel(_ key: TOML.Key, _ isQuoted: Bool) -> TOML.Key {
        !isQuoted && key == "a_b" ? "aB" : key
    }

    @Test
    func `two spellings that alternate are one array of tables with its tables`() throws {
        let document = "[[a_b]]\nx = 1\n[aB.c]\ny = 2\n[[aB]]\nx = 3\n[a_b.c]\ny = 4\n"
        let table = try TOML.Parse.table(document, respelling: Self.camel)
        #expect(table == ["aB": .array([.table(["x": .integer(1), "c": .table(["y": .integer(2)])]), .table(["x": .integer(3), "c": .table(["y": .integer(4)])])])])
    }

    @Test(arguments: ["a_b = 1\naB = 2\n", "[a_b]\n[aB]\n", "a_b = {}\n[aB.one]\n", "t = {a_b = 1, aB = 2}"])
    func `the rules for tables hold for the joined key`(_ document: String) {
        #expect(throws: TOML.Parse.Error.self) { try TOML.Parse.table(document, respelling: Self.camel) }
        #expect(throws: TOML.Parse.Error.self) { try TOML.Parse.source(document, respelling: Self.camel) }
    }

    @Test
    func `a quoted key keeps its spelling`() throws {
        let table = try TOML.Parse.table("\"a_b\" = 1\naB = 2\n", respelling: Self.camel)
        #expect(table.keys == ["a_b", "aB"])
    }

    @Test
    func `without a respelling the two keys are two keys`() throws {
        #expect(try TOML.Parse.table("a_b = 1\naB = 2\n").keys == ["a_b", "aB"])
    }
}
