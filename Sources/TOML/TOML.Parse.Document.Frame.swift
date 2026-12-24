extension TOML.Parse.Document {
    struct Frame {
        let start: Int
        let level: UInt
        var content: Content
    }
}
