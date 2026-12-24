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
            _ = try day(Calendar.Gregorian.Moment(secondsSinceEpoch: Int(value.time.seconds) - 1).date)
            text += value.description

        case .dateTime(let value):
            text += try stamp(value.time) + value.offset.description

        case .localDateTime(let moment):
            text += try stamp(moment)

        case .localDate(let date):
            text += try day(date)

        case .localTime(let time):
            text += IETF.RFC.`3339`.PartialTime(time).description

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

    private static func day(_ date: Calendar.Gregorian.Date) throws(TOML.Write.Error) -> String {
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try IETF.RFC.`3339`.FullDate(date).description
        } catch {
            throw .year(date.year)
        }
    }

    private static func stamp(_ moment: Calendar.Gregorian.Moment) throws(TOML.Write.Error) -> String {
        try day(moment.date) + "T" + IETF.RFC.`3339`.PartialTime(Calendar.Day.Time(moment)).description
    }
}
