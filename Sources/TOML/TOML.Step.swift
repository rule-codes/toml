extension TOML {
    public enum Step: Sendable, Hashable {
        case key(Key)
        case index(Int)
    }
}
