extension TOML.Parse {
    struct Tree<Value: Shape> {
        private var nodes: [Node]
        private let depth: UInt
        private var deepest: UInt = 0

        init(_ definition: TOML.Source.Table.Definition, depth: UInt) {
            nodes = []
            nodes.reserveCapacity(4)
            nodes.append(Node(.table(definition), level: 0, at: 0..<0, name: 0..<0))
            self.depth = depth
        }
    }
}

extension TOML.Parse.Tree {
    static var root: Int { 0 }

    mutating func header(
        _ path: [TOML.Parse.Part],
        at place: Range<Int>
    ) throws(TOML.Parse.Fault) -> Int {
        let (parent, last) = try parent(of: path)
        guard let node = nodes[parent].children[last.key] else {
            return try add(.table(.header), last, at: place, to: parent)
        }
        guard nodes[node].isTable(.implied) else {
            throw .init(.duplicateKey(last.key), at: last.place.lowerBound)
        }
        nodes[node].kind = .table(.header)
        nodes[node].place = place
        return node
    }

    mutating func element(
        _ path: [TOML.Parse.Part],
        at place: Range<Int>
    ) throws(TOML.Parse.Fault) -> Int {
        let (parent, last) = try parent(of: path)
        let held = nodes[parent].children[last.key]
        let list = if let held { held } else { try add(.tables, last, at: place, to: parent) }
        guard nodes[list].isTables else {
            throw .init(.duplicateKey(last.key), at: last.place.lowerBound)
        }
        let element = try add(.table(.header), last, at: place, level: nodes[list].level + 1)
        nodes[list].elements.append(element)
        return element
    }

    mutating func set(
        _ value: Value,
        at path: [TOML.Parse.Part],
        in table: Int
    ) throws(TOML.Parse.Fault) {
        var table = table
        for part in path.dropLast() {
            guard let node = nodes[table].children[part.key] else {
                table = try add(.table(.dotted), part, at: part.place, to: table)
                continue
            }
            guard nodes[node].isTable(.dotted) else {
                throw .init(.closedTable(part.key), at: part.place.lowerBound)
            }
            table = node
        }
        guard let last = path.last else { return }
        guard nodes[table].children[last.key] == nil else {
            throw .init(.duplicateKey(last.key), at: last.place.lowerBound)
        }
        _ = try add(.value(value), last, at: last.place, to: table)
    }

    func level(of table: Int, under path: [TOML.Parse.Part]) -> UInt {
        nodes[table].level + UInt(path.count)
    }

    mutating func finish() -> Value.Members {
        if deepest > UInt(TOML.Container.height) {
            for index in nodes.indices.reversed() where nodes[index].level > UInt(TOML.Container.height) {
                nodes[index].kind = .value(value(of: index))
            }
        }
        return members(of: Self.root)
    }

    private func members(of index: Int) -> Value.Members {
        let definition: TOML.Source.Table.Definition = if case .table(let held) = nodes[index].kind { held } else { .header }
        var members = Value.members(definition)
        for key in nodes[index].keys {
            guard let child = nodes[index].children[key] else { continue }
            Value.add(value(of: child), at: .init(key: key, place: nodes[child].name), to: &members)
        }
        return members
    }

    private func value(of index: Int) -> Value {
        switch nodes[index].kind {
        case .value(let value): value
        case .tables: .array(nodes[index].elements.map(value(of:)), at: nodes[index].place)
        case .table: .table(members(of: index), at: nodes[index].place)
        }
    }

    private mutating func parent(
        of path: [TOML.Parse.Part]
    ) throws(TOML.Parse.Fault) -> (table: Int, last: TOML.Parse.Part) {
        var path = path
        let last = path.removeLast()
        var table = Self.root
        for part in path {
            guard let node = nodes[table].children[part.key] else {
                table = try add(.table(.implied), part, at: part.place, to: table)
                continue
            }
            switch nodes[node].kind {
            case .table:
                table = node

            case .tables:
                table = nodes[node].elements.last ?? node

            case .value:
                throw .init(.closedTable(part.key), at: part.place.lowerBound)
            }
        }
        return (table, last)
    }

    private mutating func add(
        _ kind: Node.Kind,
        _ part: TOML.Parse.Part,
        at place: Range<Int>,
        to table: Int
    ) throws(TOML.Parse.Fault) -> Int {
        let node = try add(kind, part, at: place, level: nodes[table].level + 1)
        nodes[table].keys.append(part.key)
        nodes[table].children[part.key] = node
        return node
    }

    private mutating func add(
        _ kind: Node.Kind,
        _ part: TOML.Parse.Part,
        at place: Range<Int>,
        level: UInt
    ) throws(TOML.Parse.Fault) -> Int {
        if case .value = kind {} else if level > depth { throw .init(.depthLimit, at: part.place.lowerBound) }
        deepest = max(deepest, level)
        let node = nodes.count
        nodes.append(Node(kind, level: level, at: place, name: part.place))
        return node
    }
}
