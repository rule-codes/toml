extension TOML {
    public struct Table: Sendable {
        private var plain = Content()
        private(set) var tall: Storage?
        private(set) var height: UInt8 = 1

        public init() {}
    }
}

extension TOML.Table {
    var content: Content { tall?.content ?? plain }

    public var keys: [TOML.Key] { content.keys }

    public subscript(key: TOML.Key) -> TOML.Value? {
        get {
            guard let tall else { return plain.values[key] }
            return tall.content.values[key]
        }
        set {
            let below = newValue?.height ?? 0
            guard tall == nil, !TOML.Value.isTall(above: below) else { return setTall(newValue, for: key, below: below) }
            height = Swift::max(height, below &+ 1)
            plain.set(newValue, for: key)
        }
    }

    private mutating func setTall(_ value: TOML.Value?, for key: TOML.Key, below: UInt8) {
        var storage: Storage
        if let held = tall {
            storage = held
            tall = nil
            if !TOML.isOwned(&storage) {
                storage = Storage(storage.content)
            }
        } else {
            storage = Storage(plain)
            plain = Content()
            height = below
        }
        storage.set(value, for: key)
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
