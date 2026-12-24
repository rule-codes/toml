extension TOML.Parse {
    protocol Shape {
        associatedtype Members

        static func scalar(_ value: TOML.Value, at place: Range<Int>) -> Self
        static func faulty(_ fault: Fault, at place: Range<Int>) throws(Fault) -> Self
        static func array(_ elements: [Self], at place: Range<Int>) -> Self
        static func table(_ members: Members, at place: Range<Int>) -> Self
        static func members(_ definition: TOML.Source.Table.Definition) -> Members
        static func add(_ value: Self, at part: Part, to members: inout Members)
    }
}

extension TOML.Value: TOML.Parse.Shape {
    static func scalar(_ value: TOML.Value, at _: Range<Int>) -> Self { value }

    static func faulty(_ fault: TOML.Parse.Fault, at _: Range<Int>) throws(TOML.Parse.Fault) -> Self { throw fault }

    static func array(_ elements: [Self], at _: Range<Int>) -> Self { .array(TOML.Array(elements)) }

    static func table(_ members: TOML.Table, at _: Range<Int>) -> Self { .table(members) }

    static func members(_: TOML.Source.Table.Definition) -> TOML.Table { TOML.Table() }

    static func add(_ value: Self, at part: TOML.Parse.Part, to members: inout TOML.Table) {
        members[part.key] = value
    }
}
