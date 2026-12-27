extension TOML {
    static func isOwned(_ storage: inout some AnyObject) -> Bool {
        isKnownUniquelyReferenced(&storage)
    }
}
