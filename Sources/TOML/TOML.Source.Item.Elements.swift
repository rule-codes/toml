extension TOML.Source.Item {
    // SAFETY: the items are set once and dropped only in `deinit`.
    final class Elements: TOML.Container, @unchecked Sendable {
        private(set) var items: [TOML.Source.Item]

        init(_ items: [TOML.Source.Item]) {
            self.items = items
        }

        deinit {
            release()
        }

        override func surrender(to pending: inout [TOML.Container]) {
            super.surrender(to: &pending)
            for item in items {
                if let container = item.container { pending.append(container) }
            }
            items = []
        }
    }
}
