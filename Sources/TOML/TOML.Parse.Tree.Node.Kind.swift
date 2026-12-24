extension TOML.Parse.Tree.Node {
    enum Kind {
        case table(TOML.Source.Table.Definition)
        case tables
        case value(Value)
    }
}
