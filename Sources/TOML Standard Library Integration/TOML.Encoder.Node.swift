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
}
