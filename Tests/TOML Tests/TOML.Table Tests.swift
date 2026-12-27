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

    private static func nested(_ depth: Int) -> TOML.Value {
        var value = TOML.Value.integer(1)
        for index in 0..<depth {
            value = index.isMultiple(of: 2) ? .array([value]) : .table(["a": value])
        }
        return value
    }

    @Test(arguments: [0, 31, 32, 40])
    func `a copy of a table changes alone, however deep its values are`(_ depth: Int) {
        let deep = Self.nested(depth)
        var table: TOML.Table = ["a": .integer(1), "deep": deep]
        let copy = table
        table["a"] = .integer(2)
        table["b"] = .integer(3)
        #expect(copy.keys == ["a", "deep"])
        #expect(copy["a"] == .integer(1))
        #expect(table.keys == ["a", "deep", "b"])
        #expect(table["a"] == .integer(2))
        #expect(table["deep"] == deep)
        table["b"] = nil
        table["b"] = nil
        #expect(table.keys == ["a", "deep"])
        #expect(table != copy)
        table["a"] = .integer(1)
        #expect(table == copy)
        #expect(table.hashValue == copy.hashValue)
    }

    @Test
    func `a deep value outlives the table it was read from`() throws {
        let depth = 100
        let source = "a = " + String(repeating: "[{b = ", count: depth) + "1" + String(repeating: "}]", count: depth)
        var value = try #require(try TOML.Parse.table(source)["a"])
        for _ in 0..<depth {
            value = try #require(value.array?.first?.table?["b"])
        }
        #expect(value == .integer(1))
    }

    @Test
    func `values that differ in kind, length or keys are not equal`() {
        #expect(TOML.Table() == [:])
        #expect(["a": .array([])] as TOML.Table != ["a": .table([:])])
        #expect(["a": .array([.integer(1)])] as TOML.Table != ["a": .integer(1)])
        #expect(["a": .table([:])] as TOML.Table != ["a": .integer(1)])
        #expect(["a": .array([.integer(1)])] as TOML.Table != ["a": .array([.integer(1), .integer(1)])])
        #expect(["a": .integer(1)] as TOML.Table != ["b": .integer(1)])
        #expect(["a": .integer(1)] as TOML.Table != ["a": .integer(1), "b": .integer(1)])
    }
}
