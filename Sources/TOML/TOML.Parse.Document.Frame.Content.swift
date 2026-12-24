extension TOML.Parse.Document.Frame {
    enum Content {
        case array([Value])
        case table(TOML.Parse.Tree<Value>, [TOML.Parse.Part])
        case empty
    }
}
