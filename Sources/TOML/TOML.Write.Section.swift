extension TOML.Write {
    struct Section {
        let table: TOML.Table
        let name: String
        let header: String?
    }
}
