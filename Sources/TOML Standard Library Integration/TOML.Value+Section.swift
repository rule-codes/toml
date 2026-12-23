internal import TOML

extension TOML.Value {
    internal var isSection: Swift::Bool {
        switch self {
        case .table: true
        case .array(let array): !array.isEmpty && array.allSatisfy { $0.table != nil }
        default: false
        }
    }
}
