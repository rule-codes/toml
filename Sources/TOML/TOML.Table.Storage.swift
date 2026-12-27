extension TOML.Table {
    // SAFETY: only `set(_:for:)` and `surrender(to:)` write the content, and their caller holds the last reference: `deinit`, or a check by `TOML.isOwned(_:)`.
    final class Storage: @unchecked Sendable {
        private(set) var content: Content

        init(_ content: Content) {
            self.content = content
        }

        deinit {
            var pending: [TOML.Value.Container] = []
            surrender(to: &pending)
            TOML.Value.Container.release(&pending)
        }
    }
}

extension TOML.Table.Storage {
    func set(_ value: TOML.Value?, for key: TOML.Key) {
        content.set(value, for: key)
    }

    func surrender(to pending: inout [TOML.Value.Container]) {
        for value in content.values.values {
            if let container = value.container { pending.append(container) }
        }
        content = TOML.Table.Content()
    }
}
