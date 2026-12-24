extension TOML.Source.Item {
    public enum Content: Sendable {
        case scalar(TOML.Value)
        case fault(TOML.Parse.Error.Reason)
        case array([TOML.Source.Item])
        case table(TOML.Source.Table)
    }
}
