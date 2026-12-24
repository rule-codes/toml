extension TOML.Write {
    enum Piece {
        case text(String)
        case value(TOML.Value)
    }
}
