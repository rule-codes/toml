extension EncodingError {
    internal init(
        refusing value: some Any,
        at codingPath: [any CodingKey],
        because debugDescription: Swift::String,
        underlying: (any Swift::Error)? = nil
    ) {
        self = .invalidValue(
            value,
            Context(codingPath: codingPath, debugDescription: debugDescription, underlyingError: underlying)
        )
    }
}
