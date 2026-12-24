extension TOML.Source.Item {
    enum Held: Sendable {
        case scalar(TOML.Value)
        case fault(TOML.Parse.Error.Reason)
        case array([TOML.Source.Item])
        case table(TOML.Source.Table)
        case tallArray(Elements)
        case tallTable(Subtable)
    }
}
