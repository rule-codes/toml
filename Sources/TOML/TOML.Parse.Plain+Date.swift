internal import ASCII
internal import Calendar
internal import Calendar_Gregorian
internal import IETF_RFC_3339

extension TOML.Parse.Plain {
    func date() throws(TOML.Parse.Error.Reason) -> TOML.Value {
        let date = try parsed { () throws(IETF.RFC.`3339`.DateTime.Error) in
            try IETF.RFC.`3339`.FullDate(String(decoding: bytes.prefix(10), as: UTF8.self)).date
        }
        guard let mark = bytes.dropFirst(10).first else {
            return .localDate(date)
        }
        guard mark == UInt8(ascii: "T") || mark == UInt8(ascii: "t") || mark == UInt8(ascii: " ") else {
            throw .invalidDateTime
        }
        let rest = bytes.dropFirst(11)
        let clock = rest.prefix {
            ASCII.Classification.isDigit($0) || $0 == UInt8(ascii: ":") || $0 == UInt8(ascii: ".")
        }
        guard clock.count < rest.count else {
            return .localDateTime(try local(clock).on(date))
        }
        let offset = String(decoding: rest.dropFirst(clock.count), as: UTF8.self)
        return .dateTime(
            try parsed { () throws(IETF.RFC.`3339`.DateTime.Error) in
                let fullTime = try IETF.RFC.`3339`.FullTime(seconds(clock) + offset)
                let moment = fullTime.partialTime.time.on(date)
                guard fullTime.partialTime.isLeapSecond else {
                    return try IETF.RFC.`3339`.DateTime(time: moment, offset: fullTime.offset)
                }
                return try IETF.RFC.`3339`.DateTime(leapSecondAfter: moment, offset: fullTime.offset)
            }
        )
    }

    func time() throws(TOML.Parse.Error.Reason) -> TOML.Value {
        .localTime(try local(bytes))
    }

    private func local(_ clock: ArraySlice<UInt8>) throws(TOML.Parse.Error.Reason) -> Calendar.Day.Time {
        let partialTime = try parsed { () throws(IETF.RFC.`3339`.DateTime.Error) in
            try IETF.RFC.`3339`.PartialTime(seconds(clock))
        }
        guard !partialTime.isLeapSecond else { throw .invalidDateTime }
        return partialTime.time
    }

    private func seconds(_ clock: ArraySlice<UInt8>) -> String {
        String(decoding: clock, as: UTF8.self) + (clock.count == 5 ? ":00" : "")
    }

    private func parsed<Value>(
        _ read: () throws(IETF.RFC.`3339`.DateTime.Error) -> Value
    ) throws(TOML.Parse.Error.Reason) -> Value {
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try read()
        } catch {
            throw .invalidDateTime
        }
    }
}
