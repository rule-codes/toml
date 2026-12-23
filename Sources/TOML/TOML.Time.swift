public import Calendar
public import Time

extension TOML {
    public struct Time: Sendable, Hashable {
        public let hour: Time::Time.Day.Hour
        public let minute: Time::Time.Hour.Minute
        public let second: Time::Time.Minute.Second
        public let millisecond: Time::Time.Second.Millisecond
        public let microsecond: Time::Time.Millisecond.Microsecond
        public let nanosecond: Time::Time.Microsecond.Nanosecond

        public init(
            hour: Time::Time.Day.Hour,
            minute: Time::Time.Hour.Minute,
            second: Time::Time.Minute.Second = .zero,
            millisecond: Time::Time.Second.Millisecond = .zero,
            microsecond: Time::Time.Millisecond.Microsecond = .zero,
            nanosecond: Time::Time.Microsecond.Nanosecond = .zero
        ) {
            self.hour = hour
            self.minute = minute
            self.second = second
            self.millisecond = millisecond
            self.microsecond = microsecond
            self.nanosecond = nanosecond
        }
    }
}

extension TOML.Time {
    public init<Date>(_ moment: Calendar.Moment<Date>) {
        self.init(
            hour: moment.hour,
            minute: moment.minute,
            second: moment.second,
            millisecond: moment.millisecond,
            microsecond: moment.microsecond,
            nanosecond: moment.nanosecond
        )
    }

    public func on<Date>(_ date: Date) -> Calendar.Moment<Date> {
        Calendar.Moment(
            date: date,
            hour: hour,
            minute: minute,
            second: second,
            millisecond: millisecond,
            microsecond: microsecond,
            nanosecond: nanosecond
        )
    }
}
