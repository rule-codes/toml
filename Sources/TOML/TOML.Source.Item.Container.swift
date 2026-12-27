extension TOML.Source.Item {
    enum Container: Sendable {
        case array(Elements)
        case table(Subtable)
    }
}

extension TOML.Source.Item.Container {
    var content: TOML.Source.Item.Content {
        switch self {
        case .array(let elements): .array(elements.items)
        case .table(let subtable): .table(subtable.table)
        }
    }

    static func release(_ pending: inout [Self]) {
        while let container = pending.popLast() {
            surrender(consume container, to: &pending)
        }
    }

    private static func surrender(_ container: consuming Self, to pending: inout [Self]) {
        switch consume container {
        case .array(var elements):
            if TOML.isOwned(&elements) { elements.surrender(to: &pending) }

        case .table(var subtable):
            if TOML.isOwned(&subtable) { subtable.surrender(to: &pending) }
        }
    }
}
