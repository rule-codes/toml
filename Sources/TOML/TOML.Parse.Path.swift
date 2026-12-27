extension TOML.Parse {
    struct Path {
        private(set) var parents: [Part] = []
        private(set) var last: Part

        init(last: Part) {
            self.last = last
        }
    }
}

extension TOML.Parse.Path {
    var count: UInt { UInt(parents.count) &+ 1 }

    mutating func append(_ part: TOML.Parse.Part) {
        parents.append(last)
        last = part
    }
}
