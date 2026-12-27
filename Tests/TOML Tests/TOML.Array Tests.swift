import TOML
import Testing

@Suite
struct `TOML.Array Tests` {
    private static func nested(_ depth: Int) -> TOML.Value {
        var value = TOML.Value.integer(7)
        for _ in 0..<depth {
            value = .array([value])
        }
        return value
    }

    @Test(arguments: [0, 31, 32, 33, 100])
    func `an array gives back its elements, however deep they are`(_ depth: Int) {
        let deep = Self.nested(depth)
        let array = TOML.Array([.integer(1), deep, .integer(3)])
        #expect(array.count == 3)
        #expect(Swift.Array(array) == [.integer(1), deep, .integer(3)])
        #expect(array.indices.map { array[$0] } == [.integer(1), deep, .integer(3)])
        #expect(TOML.Value.array(array).array == [.integer(1), deep, .integer(3)])
    }

    @Test(arguments: [31, 32, 33, 100])
    func `a deep value held elsewhere stays whole when an array of it goes`(_ depth: Int) {
        let deep = Self.nested(depth)
        for _ in 0..<2 {
            #expect(TOML.Array([deep, deep]).count == 2)
        }
        #expect(deep == Self.nested(depth))
    }

    @Test
    func `an array nested 100,000 deep that no table holds is freed`() {
        var value: TOML.Value? = Self.nested(100_000)
        #expect(value?.array?.count == 1)
        value = nil
        #expect(value == nil)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test
        func `an index at the end of an array stops the process`() async {
            await #expect(processExitsWith: .failure) { _ = TOML.Array([.integer(1)])[1] }
            await #expect(processExitsWith: .failure) {
                var deep = TOML.Value.integer(1)
                for _ in 0..<33 { deep = .array([deep]) }
                _ = TOML.Array([deep])[1]
            }
        }
    #endif
}
