extension TOML.Parse.Document {
    struct Frame {
        let start: Int
        let level: UInt
        let content: Content
    }
}
