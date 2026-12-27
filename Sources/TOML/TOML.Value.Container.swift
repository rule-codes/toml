extension TOML.Value {
    enum Container: Sendable {
        case array(TOML.Array.Storage)
        case table(TOML.Table.Storage)
    }
}

extension TOML.Value.Container {
    static func release(_ pending: inout [Self]) {
        while let container = pending.popLast() {
            surrender(consume container, to: &pending)
        }
    }

    private static func surrender(_ container: consuming Self, to pending: inout [Self]) {
        switch consume container {
        case .array(var storage):
            if TOML.isOwned(&storage) { storage.surrender(to: &pending) }

        case .table(var storage):
            if TOML.isOwned(&storage) { storage.surrender(to: &pending) }
        }
    }
}
