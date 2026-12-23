internal import TOML

extension TOML.Encoder.Node {
    internal final class Members {
        internal var keys: [TOML.Key] = []
        internal var nodes: [TOML.Key: TOML.Encoder.Node] = [:]
    }
}

extension TOML.Encoder.Node.Members {
    internal func node(for key: TOML.Key) -> TOML.Encoder.Node {
        if let existing = nodes[key] { return existing }
        let node = TOML.Encoder.Node()
        keys.append(key)
        nodes[key] = node
        return node
    }
}
