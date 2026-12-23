internal import TOML

extension TOML.Encoder.Node {
    internal enum State {
        case empty
        case `nil`
        case value(TOML.Value)
        case array(Elements)
        case table(Members)
    }
}
