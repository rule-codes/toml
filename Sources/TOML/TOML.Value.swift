public import Calendar_Gregorian
public import IETF_RFC_3339

extension TOML {
    public enum Value: Sendable, Hashable {
        case string(String)
        case integer(Int64)
        case float(Double)
        case boolean(Bool)
        case dateTime(IETF.RFC.`3339`.DateTime)
        case localDateTime(Calendar.Gregorian.Moment)
        case localDate(Calendar.Gregorian.Date)
        case localTime(Time)
        case array(TOML.Array)
        case table(Table)
    }
}

extension TOML.Value {
    public var string: String? {
        if case .string(let value) = self { value } else { nil }
    }

    public var integer: Int64? {
        if case .integer(let value) = self { value } else { nil }
    }

    public var float: Double? {
        if case .float(let value) = self { value } else { nil }
    }

    public var boolean: Bool? {
        if case .boolean(let value) = self { value } else { nil }
    }

    public var array: [TOML.Value]? {
        if case .array(let value) = self { value.elements } else { nil }
    }

    public var table: TOML.Table? {
        if case .table(let value) = self { value } else { nil }
    }
}
