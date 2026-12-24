extension TOML {
    // SAFETY: a subclass changes its stored content only while one reference holds it, and in `deinit`.
    class Container: @unchecked Sendable {
        func surrender(to _: inout [TOML.Container]) {}
    }
}

extension TOML.Container {
    static var height: UInt8 { 32 }

    final func release() {
        var pending: [TOML.Container] = []
        surrender(to: &pending)
        while var container = pending.popLast() {
            if isKnownUniquelyReferenced(&container) { container.surrender(to: &pending) }
        }
    }
}
