extension TOML.Source.Table {
    public enum Definition: Sendable, Hashable {
        case document
        case header
        case implied
        case dotted
        case inline
    }
}
