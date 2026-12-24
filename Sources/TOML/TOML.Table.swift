extension TOML {
    public struct Table: Sendable {
        private var plainKeys: [Key] = []
        private var plainValues: [Key: Value] = [:]
        private(set) var tall: Storage?
        private(set) var height: UInt8 = 1

        public init() {}
    }
}

extension TOML.Table {
    public var keys: [TOML.Key] { tall?.keys ?? plainKeys }

    var values: [TOML.Key: TOML.Value] { tall?.values ?? plainValues }

    public subscript(key: TOML.Key) -> TOML.Value? {
        get {
            guard let tall else { return plainValues[key] }
            return tall.values[key]
        }
        set {
            let below = newValue?.height ?? 0
            guard tall == nil, below < TOML.Container.height else { return setTall(newValue, for: key, below: below) }
            height = Swift::max(height, below + 1)
            let isHeld = plainValues[key] != nil
            plainValues[key] = newValue
            if isHeld, newValue == nil {
                plainKeys.removeAll { $0 == key }
            } else if !isHeld, newValue != nil {
                plainKeys.append(key)
            }
        }
    }

    private mutating func setTall(_ value: TOML.Value?, for key: TOML.Key, below: UInt8) {
        var storage: Storage
        if let held = tall {
            storage = held
            tall = nil
            if !isKnownUniquelyReferenced(&storage) {
                storage = Storage(keys: storage.keys, values: storage.values)
            }
        } else {
            storage = Storage(keys: plainKeys, values: plainValues)
            plainKeys = []
            plainValues = [:]
            height = below
        }
        let isHeld = storage.values[key] != nil
        storage.values[key] = value
        if isHeld, value == nil {
            storage.keys.removeAll { $0 == key }
        } else if !isHeld, value != nil {
            storage.keys.append(key)
        }
        tall = storage
    }
}

extension TOML.Table: Hashable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        TOML.Value.areEqual([(.table(lhs), .table(rhs))])
    }

    public func hash(into hasher: inout Hasher) {
        TOML.Value.table(self).hashNested(into: &hasher)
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
