extension TOML.Source.Item {
    // SAFETY: only `surrender(to:)` writes the table, and its caller holds the last reference: `deinit`, or a check by `TOML.isOwned(_:)`.
    final class Subtable: @unchecked Sendable {
        private(set) var table: TOML.Source.Table

        init(_ table: TOML.Source.Table) {
            self.table = table
        }

        deinit {
            var pending: [TOML.Source.Item.Container] = []
            surrender(to: &pending)
            TOML.Source.Item.Container.release(&pending)
        }
    }
}

extension TOML.Source.Item.Subtable {
    func surrender(to pending: inout [TOML.Source.Item.Container]) {
        for entry in table.entries {
            if let container = entry.item.container { pending.append(container) }
        }
        table.entries = []
    }
}
