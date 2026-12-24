import Calendar
import Calendar_Gregorian
import IETF_RFC_3339
import TOML

enum Fixture {
    static func failure(_ source: String, limits: TOML.Limits = .default) -> String? {
        do throws(TOML.Parse.Error) {
            _ = try TOML.Parse.table(source, limits: limits)
            return nil
        } catch {
            return "\(error.location) \(error.reason)"
        }
    }

    static func describe(_ table: TOML.Table) -> String {
        let keys = table.keys.sorted { $0.text.utf8.lexicographicallyPrecedes($1.text.utf8) }
        return "{" + keys.map { escape($0.text) + ": " + (table[$0].map(describe) ?? "") }.joined(separator: ", ") + "}"
    }

    static func describe(_ value: TOML.Value) -> String {
        switch value {
        case .string(let string): "'" + escape(string) + "'"
        case .integer(let integer): "integer \(integer)"
        case .float(let float): "float " + (float.isNaN ? "nan" : float.description)
        case .boolean(let boolean): "boolean \(boolean)"
        case .dateTime(let value): "datetime " + value.description
        case .localDateTime(let moment): "datetime-local " + stamp(moment)
        case .localDate(let date): "date-local " + stamp(Calendar.Moment(date: date)).prefix(10)

        case .localTime(let time):
            "time-local " + stamp(time.on(Calendar.Gregorian.Moment(secondsSinceEpoch: 0).date)).dropFirst(11)

        case .array(let array): "[" + array.map(describe).joined(separator: ", ") + "]"
        case .table(let table): describe(table)
        }
    }

    private static func stamp(_ moment: Calendar.Gregorian.Moment) -> String {
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return String(try IETF.RFC.`3339`.DateTime(time: moment).description.dropLast())
        } catch {
            return "no text: \(error)"
        }
    }

    private static func escape(_ text: String) -> String {
        text.unicodeScalars.map { scalar in
            (33..<127).contains(scalar.value) && scalar != "\"" && scalar != "\\"
                ? String(scalar) : "<" + String(scalar.value, radix: 16) + ">"
        }.joined()
    }
}
