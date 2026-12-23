#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import TOML
    import Testing

    extension Allocations {
        // CEILING: A table holds an array of its keys and a dictionary of its values.
        @Test
        func `a table of one pair holds its key and its value`() {
            Self.record("TOML.Table.init(dictionaryLiteral:)", expected: 2) {
                Benchmark.consume(TOML.Table(dictionaryLiteral: ("a", .integer(1))))
            }
        }
    }
#endif
