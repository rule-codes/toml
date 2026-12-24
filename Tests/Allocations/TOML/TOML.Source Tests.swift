#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import TOML
    import Testing

    extension Allocations {
        @Test
        func `a place and an item by its key are read without an allocation`() throws {
            let table = try TOML.Parse.source("a = 1").table
            let entry = try #require(table.entries.first)
            let key: TOML.Key = "a"
            Self.record("TOML.Source.Entry.range", expected: 0) { Benchmark.consume(entry.range) }
            Self.record("TOML.Source.Item.range", expected: 0) { Benchmark.consume(entry.item.range) }
            Self.record("TOML.Source.Table.subscript(_:)", expected: 0) { Benchmark.consume(table[key]) }
        }
    }
#endif
