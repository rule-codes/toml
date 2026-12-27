extension DecodingError {
    internal init(mismatched type: Any.Type, _ context: Context) {
        self = .typeMismatch(type, context)
    }

    internal init(missing type: Any.Type, _ context: Context) {
        self = .valueNotFound(type, context)
    }

    internal init(missing key: some CodingKey, _ context: Context) {
        self = .keyNotFound(key, context)
    }

    internal init(corrupted context: Context) {
        self = .dataCorrupted(context)
    }
}
