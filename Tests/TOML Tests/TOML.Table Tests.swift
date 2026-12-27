import TOML
import Testing

@Suite
struct `TOML.Table Tests` {
    @Test
    func `a key set again keeps its place, and one set to nil goes`() {
        var table: TOML.Table = ["a": .integer(1), "b": .integer(2), "c": .integer(3)]
        table["a"] = .integer(4)
        table["b"] = nil
        table["d"] = nil
        #expect(table.keys == ["a", "c"])
        #expect(table["a"] == .integer(4))
        #expect(table["b"] == nil)
    }

    @Test
    func `tables with the same pairs in another order are equal`() {
        let one: TOML.Table = ["a": .integer(1), "b": .integer(2)]
        let two: TOML.Table = ["b": .integer(2), "a": .integer(1)]
        #expect(one == two)
        #expect(one.hashValue == two.hashValue)
        #expect(one != ["a": .integer(1)])
    }

    @Test
    func `keys are compared by their code points, without normalization`() throws {
        let table = try TOML.Parse.table("\"\u{e9}\" = 1\n\"e\u{301}\" = 2")
        #expect(table.keys.count == 2)
        #expect(table[TOML.Key("\u{e9}")] == .integer(1))
        #expect(TOML.Key("\u{e9}") != TOML.Key("e\u{301}"))
        #expect(TOML.Key("a b").description == "a b")
    }

    @Test
    func `a key of a tall table set to nil goes`() {
        var tall = TOML.Value.integer(1)
        for _ in 0..<40 {
            tall = .array([tall])
        }
        var table: TOML.Table = ["a": .integer(1)]
        table["b"] = tall
        table["c"] = .integer(3)
        table["b"] = nil
        #expect(table.keys == ["a", "c"])
        #expect(table["b"] == nil)
    }

    @Test
    func `arrays with the same elements are equal and hash alike`() {
        let one: TOML.Array = [.integer(1), .array([.integer(2)])]
        let two: TOML.Array = [.integer(1), .array([.integer(2)])]
        #expect(one == two)
        #expect(one.hashValue == two.hashValue)
        #expect(one != [.integer(1)])
    }
}
