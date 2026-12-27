extension TOML {
    public enum Write {}
}

extension TOML.Write {
    public static func text(_ table: TOML.Table) throws(TOML.Write.Error) -> String {
        var text = ""
        try body(table, into: &text)
        return text
    }

    private static func body(_ table: TOML.Table, into text: inout String) throws(TOML.Write.Error) {
        var pending = [Section(table: table, name: "", header: nil)]
        while let section = pending.popLast() {
            if let header = section.header {
                if !text.isEmpty { text += "\n" }
                text += header + "\n"
            }
            let table = section.table
            var lines = table.keys
            var sections: [TOML.Key] = []
            while let key = lines.last, isSection(table[key]) {
                sections.append(key)
                _ = lines.popLast()
            }
            for key in lines {
                if let value = table[key] {
                    text += self.key(key) + " = "
                    try write(value, into: &text)
                    text += "\n"
                }
            }
            for key in sections {
                let name = section.name + (section.name.isEmpty ? "" : ".") + self.key(key)
                if let child = table[key]?.table {
                    pending.append(Section(table: child, name: name, header: "[" + name + "]"))
                }
                for element in (table[key]?.array ?? []).reversed() {
                    if let child = element.table {
                        pending.append(Section(table: child, name: name, header: "[[" + name + "]]"))
                    }
                }
            }
        }
    }

    private static func isSection(_ value: TOML.Value?) -> Bool {
        switch value {
        case .table: true
        case .array(let array): !array.isEmpty && array.allSatisfy { $0.table != nil }
        default: false
        }
    }

    static func key(_ key: TOML.Key) -> String {
        !key.text.isEmpty && key.text.utf8.allSatisfy(TOML.Parse.isBare) ? key.text : quoted(key.text)
    }

    static func quoted(_ string: String) -> String {
        var text: [UInt8] = []
        text.reserveCapacity(string.utf8.count + 2)
        text.append(UInt8(ascii: "\""))
        for byte in string.utf8 {
            switch byte {
            case UInt8(ascii: "\""), UInt8(ascii: "\\"): text += [UInt8(ascii: "\\"), byte]

            case UInt8(ascii: "\n"): text += [UInt8(ascii: "\\"), UInt8(ascii: "n")]

            case UInt8(ascii: "\r"): text += [UInt8(ascii: "\\"), UInt8(ascii: "r")]

            case UInt8(ascii: "\t"): text += [UInt8(ascii: "\\"), UInt8(ascii: "t")]

            case 0..<0x20, 0x7F: text += "\\u00\(byte < 0x10 ? "0" : "")\(String(byte, radix: 16, uppercase: true))".utf8

            default: text.append(byte)
            }
        }
        text.append(UInt8(ascii: "\""))
        return String(decoding: text, as: UTF8.self)
    }
}
