extension TOML.Parse.Tree {
    struct Node {
        var kind: Kind
        let level: UInt
        var keys: [TOML.Key] = []
        var children: [TOML.Key: Int] = [:]
        var elements: [Int] = []

        init(_ kind: Kind, level: UInt) {
            self.kind = kind
            self.level = level
        }
    }
}
