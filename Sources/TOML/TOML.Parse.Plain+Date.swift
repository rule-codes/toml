internal import ASCII
internal import Calendar
internal import Calendar_Gregorian
internal import IETF_RFC_3339

extension TOML.Parse.Plain {
    func date() throws(TOML.Parse.Error.Reason) -> TOML.Value {
        let date = String(decoding: bytes.prefix(10), as: UTF8.self)
        guard let mark = bytes.dropFirst(10).first else {
            return .localDate(try moment(date + "T00:00:00Z").time.date)
        }
        guard mark == UInt8(ascii: "T") || mark == UInt8(ascii: "t") || mark == UInt8(ascii: " ") else {
            throw .invalidDateTime
        }
        let rest = bytes.dropFirst(11)
        let clock = rest.prefix {
            ASCII.Classification.isDigit($0) || $0 == UInt8(ascii: ":") || $0 == UInt8(ascii: ".")
        }
        guard clock.count < rest.count else {
            return .localDateTime(try local(date + "T" + seconds(clock) + "Z"))
        }
        let offset = String(decoding: rest.dropFirst(clock.count), as: UTF8.self)
        return .dateTime(try moment(date + "T" + seconds(clock) + offset))
    }

    func time() throws(TOML.Parse.Error.Reason) -> TOML.Value {
        .localTime(TOML.Time(try local("1970-01-01T" + seconds(bytes) + "Z")))
    }

    private func local(_ text: String) throws(TOML.Parse.Error.Reason) -> Calendar.Gregorian.Moment {
        let dateTime = try moment(text)
        guard !dateTime.isLeapSecond else { throw .invalidDateTime }
        return dateTime.time
    }

    private func seconds(_ clock: ArraySlice<UInt8>) -> String {
        String(decoding: clock, as: UTF8.self) + (clock.count == 5 ? ":00" : "")
    }

    private func moment(_ text: String) throws(TOML.Parse.Error.Reason) -> IETF.RFC.`3339`.DateTime {
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try IETF.RFC.`3339`.DateTime(text)
        } catch {
            throw .invalidDateTime
        }
    }
}
