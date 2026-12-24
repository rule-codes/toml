extension TOML.Value {
    var height: UInt8 {
        switch self {
        case .array(let array): array.height
        case .table(let table): table.height
        case .string, .integer, .float, .boolean, .dateTime, .localDateTime, .localDate, .localTime: 0
        }
    }

    var container: TOML.Container? {
        switch self {
        case .array(let array): array.tall
        case .table(let table): table.tall
        case .string, .integer, .float, .boolean, .dateTime, .localDateTime, .localDate, .localTime: nil
        }
    }
}
