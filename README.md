# toml

TOML 1.1.0 documents, read and written, also as Swift's Codable types.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/toml", branch: "main")`
- `.product(name: "TOML", package: "toml")`

## Products

- `TOML` (library): `TOML.Parse.table` reads a document as values, and `TOML.Parse.source` reads it with the place of each key and value and every value at fault. Arrays and tables nest as deep as `TOML.Limits.depth` allows, which by default is any depth that the byte limit lets through; set a lower depth for text from outside, since `TOML.Write` repeats the whole path in each section header and Codable reads by recursion. A `respelling` function says when two spellings are one key, and the rules for tables hold for that key.
- `TOML Standard Library Integration` (library): `TOML.decode` and `TOML.encode` for `Decodable` and `Encodable` types; a date or a time is read and written as ``IETF.RFC.`3339`.DateTime``, `Calendar.Gregorian.Moment`, `Calendar.Gregorian.Date` or `TOML.Time`, never as text. `TOML.decode` refuses nesting deeper than 128 unless its limits say otherwise.

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Notice

The cases in `Tests/TOML Tests/Suite.Valid.swift` and `Tests/TOML Tests/Suite.Invalid.swift` are those of [toml-test](https://github.com/toml-lang/toml-test) at commit 96fd088448ec0f4d9f061c730ed7854399c46faf, under this licence:

The MIT License (MIT)

Copyright (c) 2018 TOML authors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
