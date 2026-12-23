extension TOML {
    public struct Table: Sendable {
        public private(set) var keys: [Key] = []
        private var values: [Key: Value] = [:]

        public init() {}
    }
}

extension TOML.Table {
    public subscript(key: TOML.Key) -> TOML.Value? {
        get { values[key] }
        set {
            let isHeld = values[key] != nil
            values[key] = newValue
            if isHeld, newValue == nil {
                keys.removeAll { $0 == key }
            } else if !isHeld, newValue != nil {
                keys.append(key)
            }
        }
    }
}

extension TOML.Table: Hashable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.values == rhs.values
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(values)
    }
}

extension TOML.Table: ExpressibleByDictionaryLiteral {
    public init(dictionaryLiteral elements: (TOML.Key, TOML.Value)...) {
        self.init()
        for (key, value) in elements {
            self[key] = value
        }
    }
}
