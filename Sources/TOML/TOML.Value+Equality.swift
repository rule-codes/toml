extension TOML.Value {
    static func areEqual(_ pairs: [(TOML.Value, TOML.Value)]) -> Bool {
        var pending = pairs
        while let pair = pending.popLast() {
            switch pair {
            case (.array(let left), .array(let right)):
                guard left.count == right.count else { return false }
                pending.append(contentsOf: zip(left, right))

            case (.table(let left), .table(let right)):
                guard left.content.keys.count == right.content.keys.count else { return false }
                for (key, value) in left.content.values {
                    guard let other = right[key] else { return false }
                    pending.append((value, other))
                }

            case (.array, _), (_, .array), (.table, _), (_, .table):
                return false

            default:
                guard pair.0 == pair.1 else { return false }
            }
        }
        return true
    }

    func hashNested(into hasher: inout Hasher) {
        var pending = [self]
        while let value = pending.popLast() {
            switch value {
            case .array(let array):
                hasher.combine(array.count)
                pending.append(contentsOf: array)

            case .table(let table):
                hasher.combine(table.keys.count)
                let entries = table.content.values.sorted {
                    $0.key.text.utf8.lexicographicallyPrecedes($1.key.text.utf8)
                }
                for (key, value) in entries {
                    hasher.combine(key)
                    pending.append(value)
                }

            case .string, .integer, .float, .boolean, .dateTime, .localDateTime, .localDate, .localTime:
                hasher.combine(value)
            }
        }
    }
}
