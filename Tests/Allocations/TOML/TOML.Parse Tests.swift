#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import TOML
    import Testing

    extension Allocations {
        // CEILING: The parser holds the bytes, a node for each table and value, and the arrays and dictionaries of the table it gives.
        @Test
        func `parsing a string builds its table`() {
            Self.record("TOML.Parse.table(_: String, limits: TOML.Limits)", expected: 9) {
                do throws(TOML.Parse.Error) {
                    Benchmark.consume(try TOML.Parse.table("a = 1"))
                } catch {}
            }
        }

        // CEILING: The parser holds the bytes, a node for each table and value, and the arrays and dictionaries of the table it gives.
        @Test
        func `parsing bytes builds its table`() {
            let bytes = "a = 1".utf8.map(Byte.init(bitPattern:))
            Self.record("TOML.Parse.table(_: some Swift::Collection<Byte>, limits: TOML.Limits)", expected: 14) {
                do throws(TOML.Parse.Error) {
                    Benchmark.consume(try TOML.Parse.table(bytes))
                } catch {}
            }
        }
    }
#endif
