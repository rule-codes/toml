public import Text

extension TOML.Source {
    public struct Item: Sendable {
        let held: Held
        let height: UInt8
        let octets: Range<Int>
    }
}

extension TOML.Source.Item {
    public var content: Content {
        switch held {
        case .scalar(let value): .scalar(value)
        case .fault(let reason): .fault(reason)
        case .array(let items): .array(items)
        case .table(let table): .table(table)
        case .tallArray(let array): .array(array.items)
        case .tallTable(let table): .table(table.table)
        }
    }

    public var range: Text.Range { .init(octets: octets) }

    var container: TOML.Container? {
        switch held {
        case .scalar, .fault, .array, .table: nil
        case .tallArray(let array): array
        case .tallTable(let table): table
        }
    }
}

extension TOML.Source.Item: TOML.Parse.Shape {
    static func scalar(_ value: TOML.Value, at place: Range<Int>) -> Self {
        .init(held: .scalar(value), height: 0, octets: place)
    }

    static func faulty(_ fault: TOML.Parse.Fault, at place: Range<Int>) -> Self {
        .init(held: .fault(fault.reason), height: 0, octets: place)
    }

    static func array(_ elements: [Self], at place: Range<Int>) -> Self {
        var below: UInt8 = 0
        for element in elements {
            below = max(below, element.height)
        }
        guard below >= TOML.Container.height else { return .init(held: .array(elements), height: below + 1, octets: place) }
        return .init(held: .tallArray(Elements(elements)), height: below, octets: place)
    }

    static func table(_ members: TOML.Source.Table, at place: Range<Int>) -> Self {
        var below: UInt8 = 0
        for entry in members.entries {
            below = max(below, entry.item.height)
        }
        guard below >= TOML.Container.height else { return .init(held: .table(members), height: below + 1, octets: place) }
        return .init(held: .tallTable(Subtable(members)), height: below, octets: place)
    }

    static func members(_ definition: TOML.Source.Table.Definition) -> TOML.Source.Table {
        .init(definition)
    }

    static func add(_ value: Self, at part: TOML.Parse.Part, to members: inout TOML.Source.Table) {
        members.entries.append(.init(key: part.key, item: value, octets: part.place))
    }
}
