public import Calendar_Gregorian
public import IETF_RFC_3339

extension TOML.Write {
    // UNFROZEN: a list of failures that grows with the values TOML has no text for.
    public enum Error: Swift::Error, Hashable {
        case year(Calendar.Gregorian.Year)
        case offset(IETF.RFC.`3339`.Offset)
    }
}
