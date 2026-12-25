internal import Calendar
internal import Calendar_Gregorian
internal import IETF_RFC_3339
internal import TOML

extension TOML {
    internal struct Encoder {
        internal let node: TOML.Encoder.Node
        internal let codingPath: [any CodingKey]
        internal let userInfo: [CodingUserInfoKey: Any]
    }
}

extension TOML.Encoder: Swift.Encoder {
    internal func container<Key: CodingKey>(keyedBy type: Key.Type) -> KeyedEncodingContainer<Key> {
        KeyedEncodingContainer(TOML.Encoder.Keyed<Key>(members: node.table(), encoder: self))
    }

    internal func unkeyedContainer() -> any UnkeyedEncodingContainer {
        TOML.Encoder.Unkeyed(elements: node.array(), encoder: self)
    }

    internal func singleValueContainer() -> any SingleValueEncodingContainer {
        TOML.Encoder.Single(encoder: self)
    }
}

extension TOML.Encoder {
    internal func child(_ node: TOML.Encoder.Node, at key: some CodingKey) -> TOML.Encoder {
        TOML.Encoder(node: node, codingPath: codingPath + [key], userInfo: userInfo)
    }

    internal func set(_ value: TOML.Value) {
        node.state = .value(value)
    }

    internal func setNil() {
        node.state = .nil
    }

    internal static func double(_ value: Swift::Float) -> Double {
        guard value.isFinite, let shortest = Double(value.description) else { return Double(value) }
        return shortest
    }

    internal func integer<T: FixedWidthInteger>(_ value: T) throws(EncodingError) {
        guard let exact = Int64(exactly: value) else {
            throw .invalidValue(
                value,
                EncodingError.Context(
                    codingPath: codingPath,
                    debugDescription: "A TOML integer has 64 bits and a sign: \(value) does not fit."
                )
            )
        }
        set(.integer(exact))
    }

    private func moment(_ value: TOML.Value) throws(EncodingError) {
        var table = TOML.Table()
        table["value"] = value
        do throws(TOML.Write.Error) {
            _ = try TOML.Write.text(table)
        } catch {
            throw .invalidValue(
                value,
                EncodingError.Context(
                    codingPath: codingPath,
                    debugDescription: "TOML has no text for this date or time: \(error)",
                    underlyingError: error
                )
            )
        }
        set(value)
    }

    internal func encoded<T: Swift.Encodable>(_ value: T) throws(EncodingError) {
        if let dateTime = value as? IETF.RFC.`3339`.DateTime { return try moment(.dateTime(dateTime)) }
        if let local = value as? Calendar.Gregorian.Moment { return try moment(.localDateTime(local)) }
        if let date = value as? Calendar.Gregorian.Date { return try moment(.localDate(date)) }
        if let time = value as? TOML.Time { return try moment(.localTime(time)) }
        do throws(any Swift::Error) {
            try value.encode(to: self)
        } catch let error as EncodingError {
            throw error
        } catch {
            throw .invalidValue(
                value,
                EncodingError.Context(
                    codingPath: codingPath,
                    debugDescription:
                        "\(T.self) threw an error that was not an EncodingError; "
                        + "it is preserved as the underlying error.",
                    underlyingError: error
                )
            )
        }
    }
}

extension TOML.Encoder {
    internal func value() throws(EncodingError) -> TOML.Value? {
        switch node.state {
        case .empty:
            return .table(TOML.Table())

        case .nil:
            return nil

        case .value(let value):
            return value

        case .array(let elements):
            var array: [TOML.Value] = []
            array.reserveCapacity(elements.nodes.count)
            for (index, node) in elements.nodes.enumerated() {
                let element = child(node, at: TOML.Position.index(index))
                guard let value = try element.value() else {
                    throw .invalidValue(
                        Any?.none as Any,
                        EncodingError.Context(
                            codingPath: element.codingPath,
                            debugDescription: "A TOML array cannot hold nil."
                        )
                    )
                }
                array.append(value)
            }
            return .array(TOML.Array(array))

        case .table(let members):
            var plain: [(TOML.Key, TOML.Value)] = []
            var sections: [(TOML.Key, TOML.Value)] = []
            for key in members.keys {
                guard let node = members.nodes[key],
                    let value = try child(node, at: TOML.Position(stringValue: key.text, intValue: nil)).value()
                else { continue }
                if value.isSection { sections.append((key, value)) } else { plain.append((key, value)) }
            }
            var table = TOML.Table()
            for (key, value) in plain + sections {
                table[key] = value
            }
            return .table(table)
        }
    }
}
