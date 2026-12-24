internal import Calendar
internal import Calendar_Gregorian
internal import IETF_RFC_3339

extension TOML.Write {
    static func write(_ value: TOML.Value, into text: inout String) throws(TOML.Write.Error) {
        switch value {
        case .string(let string):
            text += quoted(string)

        case .integer(let integer):
            text += String(integer)

        case .float(let float):
            text += float.isNaN ? (float.sign == .minus ? "-nan" : "nan") : float.description

        case .boolean(let boolean):
            text += boolean ? "true" : "false"

        case .dateTime(let value) where value.isLeapSecond:
            _ = try stamp(Calendar.Gregorian.Moment(secondsSinceEpoch: Int(value.time.seconds) - 1))
            text += value.description

        case .dateTime(let value):
            text += try stamp(value.time) + value.offset.description

        case .localDateTime(let moment):
            text += try stamp(moment)

        case .localDate(let date):
            text += try stamp(Calendar.Moment(date: date)).prefix(10)

        case .localTime(let time):
            text += try stamp(time.on(epoch)).dropFirst(11)

        case .array(let array):
            text += "["
            for (index, element) in array.enumerated() {
                if index > 0 { text += ", " }
                try write(element, into: &text)
            }
            text += "]"

        case .table(let table):
            text += "{"
            for (index, key) in table.keys.enumerated() {
                guard let value = table[key] else { continue }
                text += (index > 0 ? ", " : "") + self.key(key) + " = "
                try write(value, into: &text)
            }
            text += "}"
        }
    }

    private static let epoch = Calendar.Gregorian.Moment(secondsSinceEpoch: 0).date

    private static func stamp(_ moment: Calendar.Gregorian.Moment) throws(TOML.Write.Error) -> String {
        guard (0...9999).contains(Int(moment.date.year)) else { throw .year(moment.date.year) }
        return String(IETF.RFC.`3339`.DateTime(time: moment).description.dropLast())
    }
}
