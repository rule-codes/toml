public import Byte

extension TOML {
    public enum Parse {}
}

extension TOML.Parse {
    public static func table(
        _ bytes: some Swift::Collection<Byte>,
        limits: TOML.Limits = .default
    ) throws(TOML.Parse.Error) -> TOML.Table {
        try table(octets: bytes.map(\.bitPattern), limits: limits)
    }

    public static func table(
        _ text: String,
        limits: TOML.Limits = .default
    ) throws(TOML.Parse.Error) -> TOML.Table {
        try table(octets: Array(text.utf8), limits: limits)
    }

    public static func source(
        _ bytes: some Swift::Collection<Byte>,
        limits: TOML.Limits = .default
    ) throws(TOML.Parse.Error) -> TOML.Source {
        try source(octets: bytes.map(\.bitPattern), limits: limits)
    }

    public static func source(
        _ text: String,
        limits: TOML.Limits = .default
    ) throws(TOML.Parse.Error) -> TOML.Source {
        try source(octets: Array(text.utf8), limits: limits)
    }

    private static func table(
        octets: [UInt8],
        limits: TOML.Limits
    ) throws(TOML.Parse.Error) -> TOML.Table {
        try members(TOML.Value.self, octets: octets, limits: limits).members
    }

    static func source(octets: [UInt8], limits: TOML.Limits) throws(TOML.Parse.Error) -> TOML.Source {
        let (table, faults) = try members(TOML.Source.Item.self, octets: octets, limits: limits)
        return TOML.Source(table: table, faults: faults.map { error($0, in: octets) })
    }

    private static func members<Value: Shape>(
        _: Value.Type,
        octets: [UInt8],
        limits: TOML.Limits
    ) throws(TOML.Parse.Error) -> (members: Value.Members, faults: [Fault]) {
        do throws(Fault) {
            guard UInt(octets.count) <= limits.bytes else {
                throw Fault(.byteLimit, at: Int(clamping: limits.bytes))
            }
            var document = try Document<Value>(octets, depth: limits.depth)
            return (try document.parse(), document.faults)
        } catch {
            throw self.error(error, in: octets)
        }
    }

    private static func error(_ fault: Fault, in octets: [UInt8]) -> TOML.Parse.Error {
        Error(reason: fault.reason, location: location(at: fault.offset, in: octets))
    }
}
