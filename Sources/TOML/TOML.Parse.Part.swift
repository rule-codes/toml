extension TOML.Parse {
    struct Part {
        let key: TOML.Key
        let place: Range<Int>
    }
}
