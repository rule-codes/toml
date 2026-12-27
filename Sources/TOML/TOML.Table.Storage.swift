extension TOML.Table {
    // SAFETY: the table changes its storage only while it is the only holder of it.
    final class Storage: TOML.Container, @unchecked Sendable {
        var keys: [TOML.Key]
        var values: [TOML.Key: TOML.Value]

        init(keys: [TOML.Key], values: [TOML.Key: TOML.Value]) {
            self.keys = keys
            self.values = values
        }

        deinit {
            release()
        }

        override func surrender(to pending: inout [TOML.Container]) {
            super.surrender(to: &pending)
            for value in values.values {
                if let container = value.container { pending.append(container) }
            }
            values = [:]
        }
    }
}
