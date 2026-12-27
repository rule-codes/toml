internal import Ordinal
internal import Text

extension Text.Range {
    init(octets: Range<Int>) {
        do throws(Text.Range.Error) {
            try self.init(
                start: Text.Position(_unchecked: Ordinal(UInt(bitPattern: octets.lowerBound))),
                end: Text.Position(_unchecked: Ordinal(UInt(bitPattern: octets.upperBound)))
            )
        } catch {
            preconditionFailure("a Swift range never ends before it starts")
        }
    }
}
