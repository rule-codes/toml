internal import TOML

extension TOML.Encoder {
    internal final class Node {
        internal var state: State = .empty

        internal init() {}
    }
}

extension TOML.Encoder.Node {
    internal func array() -> Elements {
        if case .array(let elements) = state { return elements }
        let elements = Elements()
        state = .array(elements)
        return elements
    }

    internal func table() -> Members {
        if case .table(let members) = state { return members }
        let members = Members()
        state = .table(members)
        return members
    }

    internal func value(at codingPath: [any CodingKey]) throws(EncodingError) -> TOML.Value? {
        switch state {
        case .empty:
            return .table(TOML.Table())

        case .nil:
            return nil

        case .value(let value):
            return value

        case .array(let elements):
            var array: [TOML.Value] = []
            array.reserveCapacity(elements.nodes.count)
            for (index, node) in elements.nodes.enumerated() {
                let path = codingPath + [TOML.Position.index(index)]
                guard let value = try node.value(at: path) else {
                    throw .invalidValue(
                        Any?.none as Any,
                        EncodingError.Context(codingPath: path, debugDescription: "A TOML array cannot hold nil.")
                    )
                }
                array.append(value)
            }
            return .array(TOML.Array(array))

        case .table(let members):
            var plain: [(TOML.Key, TOML.Value)] = []
            var sections: [(TOML.Key, TOML.Value)] = []
            for key in members.keys {
                guard let node = members.nodes[key],
                    let value = try node.value(at: codingPath + [TOML.Position(stringValue: key.text, intValue: nil)])
                else { continue }
                if value.isSection { sections.append((key, value)) } else { plain.append((key, value)) }
            }
            var table = TOML.Table()
            for (key, value) in plain + sections {
                table[key] = value
            }
            return .table(table)
        }
    }
}
