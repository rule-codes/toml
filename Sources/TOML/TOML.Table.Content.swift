extension TOML.Table {
    struct Content: Sendable {
        private(set) var keys: [TOML.Key] = []
        private(set) var values: [TOML.Key: TOML.Value] = [:]
    }
}

extension TOML.Table.Content {
    mutating func set(_ value: TOML.Value?, for key: TOML.Key) {
        if let value {
            if values.updateValue(value, forKey: key) == nil { keys.append(key) }
        } else if values.removeValue(forKey: key) != nil {
            keys.removeAll { $0 == key }
        }
    }
}
