extension TOML.Parse.Tree {
    struct Node {
        var kind: Kind
        let level: UInt
        var place: Range<Int>
        let name: Range<Int>
        var target: Int
        var members: [(key: TOML.Key, node: Int)] = []
        var children: [TOML.Key: Int] = [:]
        var elements: [Int] = []

        init(_ kind: Kind, level: UInt, at place: Range<Int>, name: Range<Int>, target: Int) {
            self.kind = kind
            self.level = level
            self.place = place
            self.name = name
            self.target = target
        }
    }
}

extension TOML.Parse.Tree.Node {
    func isTable(_ definition: TOML.Source.Table.Definition) -> Bool {
        if case .table(definition) = kind { true } else { false }
    }

    var isTables: Bool {
        if case .tables = kind { true } else { false }
    }
}
