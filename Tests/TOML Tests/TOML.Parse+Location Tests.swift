import Byte
import TOML
import Testing
import Text

@Suite
struct `TOML.Parse+Location Tests` {
    private static let document = "a = [1, {b = 2}]\n[c]\nd = 3\n"

    private static func place(of path: [TOML.Step], in document: String = document) throws(TOML.Parse.Error) -> String {
        try TOML.Parse.location(of: path, in: document.utf8.map(Byte.init(bitPattern:))).description
    }

    @Test
    func `a path leads to the value it names`() throws {
        #expect(try Self.place(of: []) == "1:1")
        #expect(try Self.place(of: [.key("a")]) == "1:5")
        #expect(try Self.place(of: [.key("a"), .index(0)]) == "1:6")
        #expect(try Self.place(of: [.key("a"), .index(1), .key("b")]) == "1:14")
        #expect(try Self.place(of: [.key("c"), .key("d")]) == "3:5")
    }

    @Test
    func `a path that leads nowhere stops at the last value it reached`() throws {
        #expect(try Self.place(of: [.key("x"), .key("a")]) == "1:1")
        #expect(try Self.place(of: [.key("a"), .index(2)]) == "1:5")
        #expect(try Self.place(of: [.key("a"), .index(-1)]) == "1:5")
        #expect(try Self.place(of: [.key("a"), .key("b")]) == "1:5")
        #expect(try Self.place(of: [.key("c"), .index(0)]) == "2:1")
        #expect(try Self.place(of: [.key("c"), .key("d"), .key("e")]) == "3:5")
    }

    @Test(arguments: ["a = 1__0", "a = "])
    func `a text that is not TOML throws the error of its reading`(_ document: String) {
        let place = #expect(throws: TOML.Parse.Error.self) { try Self.place(of: [], in: document) }
        let table = #expect(throws: TOML.Parse.Error.self) { try TOML.Parse.table(document) }
        #expect(place == table)
    }
}
