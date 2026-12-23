extension TOML.Parse.Tree.Node {
    enum Kind: Equatable {
        case implicit
        case defined
        case dotted
        case tables
        case value(TOML.Value)
    }
}
