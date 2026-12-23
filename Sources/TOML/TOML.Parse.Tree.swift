extension TOML.Parse {
    struct Tree {
        private var nodes: [Node]
        private let depth: UInt

        init(depth: UInt) {
            nodes = [Node(.defined, level: 0)]
            self.depth = depth
        }
    }
}

extension TOML.Parse.Tree {
    static let root = 0

    typealias Part = (key: TOML.Key, offset: Int)

    mutating func header(_ path: [Part]) throws(TOML.Parse.Fault) -> Int {
        let (parent, last) = try parent(of: path)
        guard let node = nodes[parent].children[last.key] else {
            return try add(.defined, last, to: parent)
        }
        guard nodes[node].kind == .implicit else {
            throw .init(.duplicateKey(last.key), at: last.offset)
        }
        nodes[node].kind = .defined
        return node
    }

    mutating func element(_ path: [Part]) throws(TOML.Parse.Fault) -> Int {
        let (parent, last) = try parent(of: path)
        let held = nodes[parent].children[last.key]
        let list = if let held { held } else { try add(.tables, last, to: parent) }
        guard nodes[list].kind == .tables else {
            throw .init(.duplicateKey(last.key), at: last.offset)
        }
        let element = try add(.defined, at: last.offset, level: nodes[list].level + 1)
        nodes[list].elements.append(element)
        return element
    }

    mutating func set(
        _ value: TOML.Value,
        at path: [Part],
        in table: Int
    ) throws(TOML.Parse.Fault) {
        var table = table
        for part in path.dropLast() {
            guard let node = nodes[table].children[part.key] else {
                table = try add(.dotted, part, to: table)
                continue
            }
            guard nodes[node].kind == .dotted else {
                throw .init(.closedTable(part.key), at: part.offset)
            }
            table = node
        }
        guard let last = path.last else { return }
        guard nodes[table].children[last.key] == nil else {
            throw .init(.duplicateKey(last.key), at: last.offset)
        }
        _ = try add(.value(value), last, to: table)
    }

    func steps(to path: [Part]) -> [TOML.Step] {
        var steps: [TOML.Step] = []
        var table = Self.root
        for part in path {
            guard let node = nodes[table].children[part.key] else { break }
            steps.append(.key(part.key))
            table = node
            guard nodes[node].kind == .tables, let last = nodes[node].elements.indices.last else { continue }
            steps.append(.index(last))
            table = nodes[node].elements[last]
        }
        return steps
    }

    func level(of table: Int, under path: [Part]) -> UInt {
        nodes[table].level + UInt(path.count)
    }

    func table(_ index: Int) -> TOML.Table {
        var table = TOML.Table()
        for key in nodes[index].keys {
            guard let child = nodes[index].children[key] else { continue }
            table[key] =
                switch nodes[child].kind {
                case .value(let value): value
                case .tables: .array(nodes[child].elements.map { .table(self.table($0)) })
                case .implicit, .defined, .dotted: .table(self.table(child))
                }
        }
        return table
    }

    private mutating func parent(
        of path: [Part]
    ) throws(TOML.Parse.Fault) -> (table: Int, last: Part) {
        var path = path
        let last = path.removeLast()
        var table = Self.root
        for part in path {
            guard let node = nodes[table].children[part.key] else {
                table = try add(.implicit, part, to: table)
                continue
            }
            switch nodes[node].kind {
            case .implicit, .defined, .dotted:
                table = node

            case .tables:
                table = nodes[node].elements.last ?? node

            case .value:
                throw .init(.closedTable(part.key), at: part.offset)
            }
        }
        return (table, last)
    }

    private mutating func add(
        _ kind: Node.Kind,
        _ part: Part,
        to table: Int
    ) throws(TOML.Parse.Fault) -> Int {
        let node = try add(kind, at: part.offset, level: nodes[table].level + 1)
        nodes[table].keys.append(part.key)
        nodes[table].children[part.key] = node
        return node
    }

    private mutating func add(
        _ kind: Node.Kind,
        at offset: Int,
        level: UInt
    ) throws(TOML.Parse.Fault) -> Int {
        if case .value = kind {} else if level > depth { throw .init(.depthLimit, at: offset) }
        let node = nodes.count
        nodes.append(Node(kind, level: level))
        return node
    }
}
