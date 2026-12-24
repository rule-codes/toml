public import Text

extension TOML.Source {
    public struct Item: Sendable {
        public let content: Content
        let octets: Range<Int>
    }
}

extension TOML.Source.Item {
    public var range: Text.Range { .init(octets: octets) }
}

extension TOML.Source.Item: TOML.Parse.Shape {
    static func scalar(_ value: TOML.Value, at place: Range<Int>) -> Self {
        .init(content: .scalar(value), octets: place)
    }

    static func faulty(_ fault: TOML.Parse.Fault, at place: Range<Int>) -> Self {
        .init(content: .fault(fault.reason), octets: place)
    }

    static func array(_ elements: [Self], at place: Range<Int>) -> Self {
        .init(content: .array(elements), octets: place)
    }

    static func table(_ members: TOML.Source.Table, at place: Range<Int>) -> Self {
        .init(content: .table(members), octets: place)
    }

    static func members(_ definition: TOML.Source.Table.Definition) -> TOML.Source.Table {
        .init(definition)
    }

    static func add(_ value: Self, at part: TOML.Parse.Part, to members: inout TOML.Source.Table) {
        members.entries.append(.init(key: part.key, item: value, octets: part.place))
    }
}
