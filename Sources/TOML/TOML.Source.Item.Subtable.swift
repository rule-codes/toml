extension TOML.Source.Item {
    // SAFETY: the table is set once and dropped only in `deinit`.
    final class Subtable: TOML.Container, @unchecked Sendable {
        private(set) var table: TOML.Source.Table

        init(_ table: TOML.Source.Table) {
            self.table = table
        }

        deinit {
            release()
        }

        override func surrender(to pending: inout [TOML.Container]) {
            super.surrender(to: &pending)
            for entry in table.entries {
                if let container = entry.item.container { pending.append(container) }
            }
            table.entries = []
        }
    }
}
