import Byte
import Ordinal
import TOML
import Testing
import Text

@Suite
struct `TOML.Source Tests` {
    private func text(_ range: Text.Range, of document: String) -> String {
        let octets = Array(document.utf8)
        return String(
            decoding: octets.indices.filter { range.contains(Text.Position(_unchecked: Ordinal(UInt($0)))) }.map { octets[$0] },
            as: UTF8.self
        )
    }

    @Test
    func `each key and value knows its text`() throws {
        let document = "\"é\" = \"a\"\n'b c' = 1979-05-27 07:32:00z\nd = [ 0x1F, {e = -0} ]\n"
        let table = try TOML.Parse.source(document).table
        #expect(table.entries.map(\.key) == ["é", "b c", "d"])
        #expect(table.entries.map { text($0.range, of: document) } == ["\"é\"", "'b c'", "d"])
        #expect(
            table.entries.map { text($0.item.range, of: document) } == [
                "\"a\"", "1979-05-27 07:32:00z", "[ 0x1F, {e = -0} ]",
            ]
        )
        guard case .array(let items)? = table["d"]?.content, case .table(let inline)? = items.last?.content else {
            Issue.record("d is not an array that ends in a table")
            return
        }
        #expect(items.map { text($0.range, of: document) } == ["0x1F", "{e = -0}"])
        #expect(inline["e"].map { text($0.range, of: document) } == "-0")
        #expect(inline["x"] == nil)
    }

    @Test
    func `a table says how it is defined`() throws {
        let document = "a.b = 1\nc = {}\n[d.e]\n[[f]]\n"
        let table = try TOML.Parse.source(document).table
        let definitions = table.entries.map { entry -> TOML.Source.Table.Definition? in
            if case .table(let table) = entry.item.content { table.definition } else { nil }
        }
        #expect(table.definition == .document)
        #expect(definitions == [.dotted, .inline, .implied, nil])
        #expect(table.entries.map { text($0.item.range, of: document) } == ["a", "{}", "d", "[[f]]"])
        guard case .table(let implied)? = table["d"]?.content, let header = implied["e"],
            case .table(let named) = header.content
        else {
            Issue.record("d.e is not a table")
            return
        }
        #expect(named.definition == .header)
        #expect(text(header.range, of: document) == "[d.e]")
    }

    @Test
    func `every scalar at fault is found in one reading`() throws {
        let document = #"""
            a = 1__0
            b = "x\q\"y"
            c = [2021-02-29, 1]
            d = """x\q
            y\""""""
            e = { f = 9223372036854775808 }
            g = 1
            """#
        let source = try TOML.Parse.source(document)
        #expect(
            source.faults.map(\.reason) == [
                .invalidValue, .invalidEscape, .invalidDateTime, .invalidEscape, .integerOverflow,
            ]
        )
        #expect(source.faults.map(\.location.description) == ["1:5", "2:7", "3:6", "4:9", "6:11"])
        guard case .fault(.invalidEscape)? = source.table["b"]?.content,
            case .scalar(.integer(1))? = source.table["g"]?.content
        else {
            Issue.record("a fault is not kept, or a value after it is lost")
            return
        }
        #expect(source.table["b"].map { text($0.range, of: document) } == #""x\q\"y""#)
        #expect(source.table["d"].map { text($0.range, of: document) } == "\"\"\"x\\q\ny\\\"\"\"\"\"\"")
    }

    @Test(arguments: ["a = \"\\q", "a = \"\\q\n\"", "a = \"\"\"\\q\"\"", "a = 1 b", "a = 1\na = 2"])
    func `a text without structure throws the error of the plain reading`(document: String) {
        let plain = #expect(throws: TOML.Parse.Error.self) { try TOML.Parse.table(document) }
        let source = #expect(throws: TOML.Parse.Error.self) { try TOML.Parse.source(document) }
        #expect(plain == source)
    }

    @Test(arguments: ["\"", "'"])
    func `a string that ends in too many quotes is a fault and not the end of the reading`(quote: String) throws {
        let quotes = String(repeating: quote, count: 3)
        let document = "a = \(quotes)x\(quotes)\(quotes)\nb = 1\n"
        let source = try TOML.Parse.source(document)
        #expect(source.faults.map(\.reason) == [.unexpectedCharacter])
        #expect(source.faults.map(\.location.description) == ["1:14"])
        #expect(source.table["a"].map { text($0.range, of: document) } == "\(quotes)x\(quotes)\(quotes)")
        #expect(source.table["b"] != nil)
        let plain = #expect(throws: TOML.Parse.Error.self) { try TOML.Parse.table(document) }
        #expect(plain == source.faults.first)
    }

    @Test
    func `every quote too many belongs to the string at fault`() throws {
        let document = "a = " + String(repeating: "\"", count: 3) + "x" + String(repeating: "\"", count: 9) + "\nb = 1\n"
        let source = try TOML.Parse.source(document)
        #expect(source.faults.map(\.location.description) == ["1:14"])
        #expect(source.table["a"].map { text($0.range, of: document) } == "\"\"\"x" + String(repeating: "\"", count: 9))
        #expect(source.table["b"] != nil)
    }

    @Test
    func `a source is read from bytes as from text`() throws {
        let source = try TOML.Parse.source("a = 1\n[b]\n".utf8.map(Byte.init(bitPattern:)))
        #expect(source.table.entries.map(\.key) == ["a", "b"])
        #expect(source.faults.isEmpty)
    }

    @Test
    func `a deep item outlives the source it was read from`() throws {
        let depth = 100
        let opening = String(repeating: "[{b = ", count: depth)
        let document = "a = " + opening + "1" + String(repeating: "}]", count: depth)
        var item = try #require(try TOML.Parse.source(document).table["a"])
        for _ in 0..<depth {
            guard case .array(let items) = item.content, case .table(let table)? = items.first?.content else {
                Issue.record("a level is lost")
                return
            }
            item = try #require(table["b"])
        }
        #expect(text(item.range, of: document) == "1")
        guard case .scalar(.integer(1)) = item.content else {
            Issue.record("the innermost value is lost")
            return
        }
    }
}
