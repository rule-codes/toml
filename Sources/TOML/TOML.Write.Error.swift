public import Calendar_Gregorian

extension TOML.Write {
    // UNFROZEN: a list of failures that grows with the values TOML has no text for.
    public enum Error: Swift::Error, Hashable {
        case year(Calendar.Gregorian.Year)
    }
}
