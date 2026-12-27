extension TOML.Parse {
    struct Tree<Value: Shape> {
        private var nodes: [Node]
        private let depth: UInt
        private var deepest: UInt = 0

        init(_ definition: TOML.Source.Table.Definition, depth: UInt) {
            nodes = []
            nodes.reserveCapacity(4)
            nodes.append(Node(.table(definition), level: 0, at: 0..<0, name: 0..<0, target: 0))
            self.depth = depth
        }
    }
}

extension TOML.Parse.Tree {
    static var root: Int { 0 }

    private subscript(index: Int) -> Node { nodes[index] }

    private mutating func update(_ index: Int, _ change: (inout Node) -> Void) { change(&nodes[index]) }

    mutating func header(
        _ path: TOML.Parse.Path,
        at place: Range<Int>
    ) throws(TOML.Parse.Fault) -> Int {
        let (parent, last) = try parent(of: path)
        guard let node = self[parent].children[last.key] else {
            return try add(.table(.header), last, at: place, to: parent)
        }
        guard self[node].isTable(.implied) else {
            throw .init(.duplicateKey(last.key), at: last.place.lowerBound)
        }
        update(node) { held in
            held.kind = .table(.header)
            held.place = place
        }
        return node
    }

    mutating func element(
        _ path: TOML.Parse.Path,
        at place: Range<Int>
    ) throws(TOML.Parse.Fault) -> Int {
        let (parent, last) = try parent(of: path)
        let held = self[parent].children[last.key]
        let list = if let held { held } else { try add(.tables, last, at: place, to: parent) }
        guard self[list].isTables else {
            throw .init(.duplicateKey(last.key), at: last.place.lowerBound)
        }
        let element = try add(.table(.header), last, at: place, level: self[list].level &+ 1)
        update(list) { held in
            held.elements.append(element)
            held.target = element
        }
        return element
    }

    mutating func set(
        _ value: Value,
        at path: TOML.Parse.Path,
        in table: Int
    ) throws(TOML.Parse.Fault) {
        var table = table
        for part in path.parents {
            guard let node = self[table].children[part.key] else {
                table = try add(.table(.dotted), part, at: part.place, to: table)
                continue
            }
            guard self[node].isTable(.dotted) else {
                throw .init(.closedTable(part.key), at: part.place.lowerBound)
            }
            table = node
        }
        let last = path.last
        guard self[table].children[last.key] == nil else {
            throw .init(.duplicateKey(last.key), at: last.place.lowerBound)
        }
        _ = try add(.value(value), last, at: last.place, to: table)
    }

    func level(of table: Int, under path: TOML.Parse.Path) -> UInt {
        self[table].level &+ path.count
    }

    mutating func finish() -> Value.Members {
        if deepest > UInt(TOML.Value.tallest) {
            for index in nodes.indices.reversed() where self[index].level > UInt(TOML.Value.tallest) {
                let value = value(of: index)
                update(index) { $0.kind = .value(value) }
            }
        }
        return members(of: Self.root)
    }

    private func members(of index: Int) -> Value.Members {
        let definition: TOML.Source.Table.Definition = if case .table(let held) = self[index].kind { held } else { .header }
        var members = Value.members(definition)
        for (key, child) in self[index].members {
            Value.add(value(of: child), at: .init(key: key, place: self[child].name), to: &members)
        }
        return members
    }

    private func value(of index: Int) -> Value {
        switch self[index].kind {
        case .value(let value): value
        case .tables: .array(self[index].elements.map(value(of:)), at: self[index].place)
        case .table: .table(members(of: index), at: self[index].place)
        }
    }

    private mutating func parent(
        of path: TOML.Parse.Path
    ) throws(TOML.Parse.Fault) -> (table: Int, last: TOML.Parse.Part) {
        var table = Self.root
        for part in path.parents {
            guard let node = self[table].children[part.key] else {
                table = try add(.table(.implied), part, at: part.place, to: table)
                continue
            }
            switch self[node].kind {
            case .table, .tables:
                table = self[node].target

            case .value:
                throw .init(.closedTable(part.key), at: part.place.lowerBound)
            }
        }
        return (table, path.last)
    }

    private mutating func add(
        _ kind: Node.Kind,
        _ part: TOML.Parse.Part,
        at place: Range<Int>,
        to table: Int
    ) throws(TOML.Parse.Fault) -> Int {
        let node = try add(kind, part, at: place, level: self[table].level &+ 1)
        update(table) { held in
            held.members.append((part.key, node))
            held.children[part.key] = node
        }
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
        nodes.append(Node(kind, level: level, at: place, name: part.place, target: node))
        return node
    }
}
