#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import TOML
    import TOML_Standard_Library_Integration
    import Testing

    extension Allocations {
        // CEILING: Reading a string parses its table and hands each value to the containers that Swift's Decodable asks for.
        @Test
        func `decoding a string builds its value`() {
            Self.record(
                "TOML.decode(_: T.Type, from: Swift::String, limits: TOML.Limits, userInfo: [CodingUserInfoKey: some Sendable])",
                expected: 27
            ) {
                do throws(DecodingError) {
                    Benchmark.consume(try TOML.decode([String: Int].self, from: "a = 1"))
                } catch {}
            }
        }

        // CEILING: Reading bytes parses their table and hands each value to the containers that Swift's Decodable asks for.
        @Test
        func `decoding bytes builds their value`() {
            let bytes = "a = 1".utf8.map(Byte.init(bitPattern:))
            Self.record(
                "TOML.decode(_: T.Type, from: some Swift::Collection<Byte>, limits: TOML.Limits, userInfo: [CodingUserInfoKey: some Sendable])",
                expected: 26
            ) {
                do throws(DecodingError) {
                    Benchmark.consume(try TOML.decode([String: Int].self, from: bytes))
                } catch {}
            }
        }

        // CEILING: Swift's Decodable reads through boxed containers and coding paths, and gives the collection it builds.
        @Test
        func `decoding a value builds its collection`() {
            let value = TOML.Value.table(["a": .integer(1)])
            Self.record("TOML.Value.decode(_:userInfo:)", expected: 12) {
                do throws(DecodingError) {
                    Benchmark.consume(try value.decode([String: Int].self))
                } catch {}
            }
        }

        // CEILING: Swift's Encodable writes through a tree of nodes, each a class instance, and gives a table with its keys.
        @Test
        func `encoding a value builds its table`() {
            Self.record("TOML.Table.init(encoding:userInfo:)", expected: 3) {
                do throws(EncodingError) {
                    Benchmark.consume(try TOML.Table(encoding: [String: Int]()))
                } catch {}
            }
        }
    }
#endif
