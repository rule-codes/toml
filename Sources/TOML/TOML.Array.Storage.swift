extension TOML.Array {
    // SAFETY: the elements are set once and dropped only in `deinit`.
    final class Storage: TOML.Container, @unchecked Sendable {
        private(set) var elements: [TOML.Value]

        init(_ elements: [TOML.Value]) {
            self.elements = elements
        }

        deinit {
            release()
        }

        override func surrender(to pending: inout [TOML.Container]) {
            super.surrender(to: &pending)
            for element in elements {
                if let container = element.container { pending.append(container) }
            }
            elements = []
        }
    }
}
