internal import TOML

extension EncodingError {
    internal init(
        refusing value: some Any,
        at encoder: TOML.Encoder,
        because debugDescription: Swift::String,
        underlying: (any Swift::Error)? = nil
    ) {
        self = .invalidValue(
            value,
            Context(codingPath: encoder.codingPath, debugDescription: debugDescription, underlyingError: underlying)
        )
    }
}
