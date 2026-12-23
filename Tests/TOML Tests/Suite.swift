import Testing

enum Suite {
    struct Case: Sendable {
        let name: String
        let source: String
        let value: String?

        init(name: String, source: String, value: String? = nil) {
            self.name = name
            self.source = source
            self.value = value
        }
    }
}

extension Suite.Case: CustomTestStringConvertible {
    var testDescription: String { name }
}
