extension TOML.Source.Item {
    // SAFETY: only `surrender(to:)` writes the items, and its caller holds the last reference: `deinit`, or a check by `TOML.isOwned(_:)`.
    final class Elements: @unchecked Sendable {
        private(set) var items: [TOML.Source.Item]

        init(_ items: [TOML.Source.Item]) {
            self.items = items
        }

        deinit {
            var pending: [TOML.Source.Item.Container] = []
            surrender(to: &pending)
            TOML.Source.Item.Container.release(&pending)
        }
    }
}

extension TOML.Source.Item.Elements {
    func surrender(to pending: inout [TOML.Source.Item.Container]) {
        for item in items {
            if let container = item.container { pending.append(container) }
        }
        items = []
    }
}
