extension TOML.Array {
    // SAFETY: only `surrender(to:)` writes the elements, and its caller holds the last reference: `deinit`, or a check by `TOML.isOwned(_:)`.
    final class Storage: @unchecked Sendable {
        private(set) var elements: [TOML.Value]

        init(_ elements: [TOML.Value]) {
            self.elements = elements
        }

        deinit {
            var pending: [TOML.Value.Container] = []
            surrender(to: &pending)
            TOML.Value.Container.release(&pending)
        }
    }
}

extension TOML.Array.Storage {
    func surrender(to pending: inout [TOML.Value.Container]) {
        for element in elements {
            if let container = element.container { pending.append(container) }
        }
        elements = []
    }
}
