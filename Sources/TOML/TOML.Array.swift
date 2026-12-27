extension TOML {
    public struct Array: Sendable {
        private let plain: [TOML.Value]
        let tall: Storage?
        let height: UInt8

        public init(_ elements: some Swift::Sequence<TOML.Value>) {
            let elements = Swift::Array(elements)
            var below: UInt8 = 0
            for element in elements {
                below = Swift::max(below, element.height)
            }
            let isTall = TOML.Value.isTall(above: below)
            plain = isTall ? [] : elements
            tall = isTall ? Storage(elements) : nil
            height = isTall ? below : below &+ 1
        }
    }
}

extension TOML.Array {
    var elements: [TOML.Value] { tall?.elements ?? plain }
}

extension TOML.Array: RandomAccessCollection {
    public var startIndex: Int { 0 }

    public var endIndex: Int { elements.count }

    public func makeIterator() -> IndexingIterator<[TOML.Value]> { elements.makeIterator() }

    public subscript(position: Int) -> TOML.Value { elements[position] }
}

extension TOML.Array: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: TOML.Value...) {
        self.init(elements)
    }
}

extension TOML.Array: Hashable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        TOML.Value.areEqual([(.array(lhs), .array(rhs))])
    }

    public func hash(into hasher: inout Hasher) {
        TOML.Value.array(self).hashNested(into: &hasher)
    }
}
