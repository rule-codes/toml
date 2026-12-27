extension TOML.Value {
    static var tallest: UInt8 { 32 }

    static func isTall(above below: UInt8) -> Bool { below >= tallest }

    var height: UInt8 {
        switch self {
        case .array(let array): array.height
        case .table(let table): table.height
        case .string, .integer, .float, .boolean, .dateTime, .localDateTime, .localDate, .localTime: 0
        }
    }

    var container: Container? {
        switch self {
        case .array(let array): array.tall.map(Container.array)
        case .table(let table): table.tall.map(Container.table)
        case .string, .integer, .float, .boolean, .dateTime, .localDateTime, .localDate, .localTime: nil
        }
    }
}
