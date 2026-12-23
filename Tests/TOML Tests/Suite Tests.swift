import Byte
import TOML
import Testing

@Suite
struct `Suite Tests` {
    @Test(arguments: Suite.valid)
    func `reads a valid case of toml-test as the value it states`(_ entry: Suite.Case) throws {
        #expect(try Fixture.describe(TOML.Parse.table(entry.source)) == entry.value)
    }

    @Test(arguments: Suite.valid)
    func `writes a valid case of toml-test as text that reads back the same, keys in order`(_ entry: Suite.Case) throws {
        let table = try TOML.Parse.table(entry.source)
        let text = try TOML.Write.text(table)
        let again = try TOML.Parse.table(text)
        #expect(Fixture.describe(again) == entry.value)
        #expect(again.keys == table.keys)
        #expect(try TOML.Write.text(again) == text)
    }

    @Test(arguments: Suite.invalid)
    func `refuses an invalid case of toml-test`(_ entry: Suite.Case) {
        #expect(throws: TOML.Parse.Error.self) { try TOML.Parse.table(entry.source) }
    }

    @Test(arguments: Suite.undecodable.map(\.name))
    func `refuses a case of toml-test that is not UTF-8`(_ name: String) throws {
        let entry = try #require(Suite.undecodable.first { $0.name == name })
        let error = #expect(throws: TOML.Parse.Error.self) {
            try TOML.Parse.table(entry.bytes.map(Byte.init(bitPattern:)))
        }
        #expect(error?.reason == .invalidEncoding)
    }

    @Test(arguments: Suite.renewed)
    func `reads what 1_0_0 refused and 1_1_0 allows`(_ entry: Suite.Case) {
        #expect(Fixture.failure(entry.source) == nil)
    }
}
