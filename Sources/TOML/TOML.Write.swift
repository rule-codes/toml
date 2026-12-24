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
            let inline = table.keys.lastIndex { !isSection(table[$0]) }.map { $0 + 1 } ?? 0
            for key in table.keys.prefix(inline) {
                guard let value = table[key] else { continue }
                text += self.key(key) + " = "
                try write(value, into: &text)
                text += "\n"
            }
            var sections: [Section] = []
            for key in table.keys.dropFirst(inline) {
                let name = section.name + (section.name.isEmpty ? "" : ".") + self.key(key)
                if let child = table[key]?.table {
                    sections.append(Section(table: child, name: name, header: "[" + name + "]"))
                }
                for element in table[key]?.array ?? [] {
                    guard let child = element.table else { continue }
                    sections.append(Section(table: child, name: name, header: "[[" + name + "]]"))
                }
            }
            pending.append(contentsOf: sections.reversed())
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
