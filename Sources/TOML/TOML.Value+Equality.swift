extension TOML.Value {
    static func areEqual(_ pairs: [(TOML.Value, TOML.Value)]) -> Bool {
        var pending = pairs
        while let pair = pending.popLast() {
            switch pair {
            case (.array(let left), .array(let right)):
                guard left.count == right.count else { return false }
                pending.append(contentsOf: zip(left, right))

            case (.table(let left), .table(let right)):
                guard left.values.count == right.values.count else { return false }
                for (key, value) in left.values {
                    guard let other = right.values[key] else { return false }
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
                hasher.combine(table.values.count)
                for key in table.values.keys.sorted(by: { $0.text.utf8.lexicographicallyPrecedes($1.text.utf8) }) {
                    guard let value = table.values[key] else { continue }
                    hasher.combine(key)
                    pending.append(value)
                }

            case .string, .integer, .float, .boolean, .dateTime, .localDateTime, .localDate, .localTime:
                hasher.combine(value)
            }
        }
    }
}
