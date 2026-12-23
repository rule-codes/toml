extension TOML.Parse {
    struct Fault: Swift::Error {
        let reason: Error.Reason
        let offset: Int

        init(_ reason: Error.Reason, at offset: Int) {
            self.reason = reason
            self.offset = offset
        }
    }
}
