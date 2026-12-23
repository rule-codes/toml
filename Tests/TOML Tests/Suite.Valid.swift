extension Suite {
    static let valid: [Case] = [
        .init(
            name: "array/array-subtables",
            source: "[[arr]]\n[arr.subtab]\nval=1\n\n[[arr]]\n[arr.subtab]\nval=2\n",
            value: "{arr: [{subtab: {val: integer 1}}, {subtab: {val: integer 2}}]}"
        ),
        .init(
            name: "array/array",
            source:
                "ints = [1, 2, 3, ]\nfloats = [1.1, 2.1, 3.1]\nstrings = [\"a\", \"b\", \"c\"]\ndates = [\n\t1987-07-05T17:45:00Z,\n\t1979-05-27T07:32:00,\n\t2006-06-01,\n\t11:00:00,\n]\ncomments = [\n         1,\n         2, #this is ok\n]\n",
            value:
                "{comments: [integer 1, integer 2], dates: [datetime 1987-07-05T17:45:00Z, datetime-local 1979-05-27T07:32:00, date-local 2006-06-01, time-local 11:00:00], floats: [float 1.1, float 2.1, float 3.1], ints: [integer 1, integer 2, integer 3], strings: ['a', 'b', 'c']}"
        ),
        .init(
            name: "array/bool",
            source: "a = [true, false]\n",
            value: "{a: [boolean true, boolean false]}"
        ),
        .init(
            name: "array/empty",
            source: "thevoid = [[[[[]]]]]\n",
            value: "{thevoid: [[[[[]]]]]}"
        ),
        .init(
            name: "array/hetergeneous",
            source: "mixed = [[1, 2], [\"a\", \"b\"], [1.1, 2.1]]\n",
            value: "{mixed: [[integer 1, integer 2], ['a', 'b'], [float 1.1, float 2.1]]}"
        ),
        .init(
            name: "array/mixed-int-array",
            source: "arrays-and-ints =  [1, [\"Arrays are not integers.\"]]\n",
            value: "{arrays-and-ints: [integer 1, ['Arrays<20>are<20>not<20>integers.']]}"
        ),
        .init(
            name: "array/mixed-int-float",
            source: "ints-and-floats = [1, 1.1]\n",
            value: "{ints-and-floats: [integer 1, float 1.1]}"
        ),
        .init(
            name: "array/mixed-int-string",
            source: "strings-and-ints = [\"hi\", 42]\n",
            value: "{strings-and-ints: ['hi', integer 42]}"
        ),
        .init(
            name: "array/mixed-string-table",
            source:
                "contributors = [\n  \"Foo Bar <foo@example.com>\",\n  { name = \"Baz Qux\", email = \"bazqux@example.com\", url = \"https://example.com/bazqux\" }\n]\n\n# Start with a table as the first element. This tests a case that some libraries\n# might have where they will check if the first entry is a table/map/hash/assoc\n# array and then encode it as a table array. This was a reasonable thing to do\n# before TOML 1.0 since arrays could only contain one type, but now it's no\n# longer.\nmixed = [{k=\"a\"}, \"b\", 1]\n",
            value: "{contributors: ['Foo<20>Bar<20><foo@example.com>', {email: 'bazqux@example.com', name: 'Baz<20>Qux', url: 'https://example.com/bazqux'}], mixed: [{k: 'a'}, 'b', integer 1]}"
        ),
        .init(
            name: "array/nested-double",
            source: "nest = [\n\t[\n\t\t[\"a\"],\n\t\t[1, 2, [3]]\n\t]\n]\n",
            value: "{nest: [[['a'], [integer 1, integer 2, [integer 3]]]]}"
        ),
        .init(
            name: "array/nested-inline-table",
            source: "a = [ { b = {} } ]\n",
            value: "{a: [{b: {}}]}"
        ),
        .init(
            name: "array/nested",
            source: "nest = [[\"a\"], [\"b\"]]\n",
            value: "{nest: [['a'], ['b']]}"
        ),
        .init(
            name: "array/nospaces",
            source: "ints = [1,2,3]\n",
            value: "{ints: [integer 1, integer 2, integer 3]}"
        ),
        .init(
            name: "array/open-parent-table",
            source: "[[parent-table.arr]]\n[[parent-table.arr]]\n[parent-table]\nnot-arr = 1\n",
            value: "{parent-table: {arr: [{}, {}], not-arr: integer 1}}"
        ),
        .init(
            name: "array/string-quote-comma-01",
            source: "title = [\n\"Client: \\\"XXXX\\\", Job: XXXX\",\n\"Code: XXXX\"\n]\n",
            value: "{title: ['Client:<20><22>XXXX<22>,<20>Job:<20>XXXX', 'Code:<20>XXXX']}"
        ),
        .init(
            name: "array/string-quote-comma-02",
            source: "title = [ \" \\\", \",]\n",
            value: "{title: ['<20><22>,<20>']}"
        ),
        .init(
            name: "array/string-with-comma-01",
            source: "title = [\n\"Client: XXXX, Job: XXXX\",\n\"Code: XXXX\"\n]\n",
            value: "{title: ['Client:<20>XXXX,<20>Job:<20>XXXX', 'Code:<20>XXXX']}"
        ),
        .init(
            name: "array/string-with-comma-02",
            source: "title = [\n\"\"\"Client: XXXX,\nJob: XXXX\"\"\",\n\"Code: XXXX\"\n]\n",
            value: "{title: ['Client:<20>XXXX,<a>Job:<20>XXXX', 'Code:<20>XXXX']}"
        ),
        .init(
            name: "array/strings",
            source: "string_array = [ \"all\", 'strings', \"\"\"are the same\"\"\", '''type''']\n",
            value: "{string_array: ['all', 'strings', 'are<20>the<20>same', 'type']}"
        ),
        .init(
            name: "array/table-array-string-backslash",
            source: "foo = [ { bar=\"\\\"{{baz}}\\\"\"} ]\n",
            value: "{foo: [{bar: '<22>{{baz}}<22>'}]}"
        ),
        .init(
            name: "array/trailing-comma",
            source: "arr-1 = [1,]\n\narr-2 = [2,3,]\n\narr-3 = [4,\n]\n\narr-4 = [\n\t5,\n\t6,\n]\n",
            value: "{arr-1: [integer 1], arr-2: [integer 2, integer 3], arr-3: [integer 4], arr-4: [integer 5, integer 6]}"
        ),
        .init(
            name: "bool/bool",
            source: "t = true\nf = false\n",
            value: "{f: boolean false, t: boolean true}"
        ),
        .init(
            name: "comment/after-literal-no-ws",
            source: "inf=inf#infinity\nnan=nan#not a number\ntrue=true#true\nfalse=false#false\n",
            value: "{false: boolean false, inf: float inf, nan: float nan, true: boolean true}"
        ),
        .init(
            name: "comment/at-eof",
            source: "# This is a full-line comment\nkey = \"value\" # This is a comment at the end of a line\n",
            value: "{key: 'value'}"
        ),
        .init(
            name: "comment/at-eof2",
            source: "# This is a full-line comment\nkey = \"value\" # This is a comment at the end of a line\n",
            value: "{key: 'value'}"
        ),
        .init(
            name: "comment/everywhere",
            source:
                "# Top comment.\n  # Top comment.\n# Top comment.\n\n# [no-extraneous-groups-please]\n\n[group] # Comment\nanswer = 42 # Comment\n# no-extraneous-keys-please = 999\n# Inbetween comment.\nmore = [ # Comment\n  # What about multiple # comments?\n  # Can you handle it?\n  #\n          # Evil.\n# Evil.\n  42, 42, # Comments within arrays are fun.\n  # What about multiple # comments?\n  # Can you handle it?\n  #\n          # Evil.\n# Evil.\n# ] Did I fool you?\n] # Hopefully not.\n\n# Make sure the space between the datetime and \"#\" isn't lexed.\ndt = 1979-05-27T07:32:12-07:00  # c\nd = 1979-05-27 # Comment\n\n[[aot]] # Comment\nk = 98 # Comment\n[[aot]]# Comment\nk = 99# Comment\n",
            value: "{aot: [{k: integer 98}, {k: integer 99}], group: {answer: integer 42, d: date-local 1979-05-27, dt: datetime 1979-05-27T07:32:12-07:00, more: [integer 42, integer 42]}}"
        ),
        .init(
            name: "comment/noeol",
            source: "# single comment without any eol characters",
            value: "{}"
        ),
        .init(
            name: "comment/nonascii",
            source: "# ~ \u{80} \u{FF} \u{D7FF} \u{E000} \u{FFFF} \u{10000} \u{10FFFF}\n",
            value: "{}"
        ),
        .init(
            name: "comment/tricky",
            source:
                "[section]#attached comment\n#[notsection]\none = \"11\"#cmt\ntwo = \"22#\"\nthree = '#'\n\nfour = \"\"\"# no comment\n# nor this\n#also not comment\"\"\"#is_comment\n\nfive = 5.5#66\nsix = 6#7\n8 = \"eight\"\n#nine = 99\nten = 10e2#1\neleven = 1.11e1#23\n\n[\"hash#tag\"]\n\"#!\" = \"hash bang\"\narr3 = [ \"#\", '#', \"\"\"###\"\"\" ]\narr4 = [ 1,# 9, 9,\n2#,9\n,#9\n3#]\n,4]\narr5 = [[[[#[\"#\"],\n[\"#\"]]]]#]\n]\ntbl1 = { \"#\" = '}#'}#}}\n\n\n",
            value:
                "{hash#tag: {#!: 'hash<20>bang', arr3: ['#', '#', '###'], arr4: [integer 1, integer 2, integer 3, integer 4], arr5: [[[[['#']]]]], tbl1: {#: '}#'}}, section: {8: 'eight', eleven: float 11.1, five: float 5.5, four: '#<20>no<20>comment<a>#<20>nor<20>this<a>#also<20>not<20>comment', one: '11', six: integer 6, ten: float 1000.0, three: '#', two: '22#'}}"
        ),
        .init(
            name: "datetime/datetime",
            source: "space = 1987-07-05 17:45:00Z\n\n# ABNF is case-insensitive, both \"Z\" and \"z\" must be supported.\nlower = 1987-07-05t17:45:00z\n",
            value: "{lower: datetime 1987-07-05T17:45:00Z, space: datetime 1987-07-05T17:45:00Z}"
        ),
        .init(
            name: "datetime/edge",
            source:
                "first-offset = 0001-01-01 00:00:00Z\nfirst-local  = 0001-01-01 00:00:00\nfirst-date   = 0001-01-01\n\nlast-offset = 9999-12-31 23:59:59Z\nlast-local  = 9999-12-31 23:59:59\nlast-date   = 9999-12-31\n",
            value:
                "{first-date: date-local 0001-01-01, first-local: datetime-local 0001-01-01T00:00:00, first-offset: datetime 0001-01-01T00:00:00Z, last-date: date-local 9999-12-31, last-local: datetime-local 9999-12-31T23:59:59, last-offset: datetime 9999-12-31T23:59:59Z}"
        ),
        .init(
            name: "datetime/invalid-date-in-string",
            source: "s = '2020-01-01x'\n",
            value: "{s: '2020-01-01x'}"
        ),
        .init(
            name: "datetime/leap-year",
            source:
                "2000-datetime       = 2000-02-29 15:15:15Z\n2000-datetime-local = 2000-02-29 15:15:15\n2000-date           = 2000-02-29\n\n2024-datetime       = 2024-02-29 15:15:15Z\n2024-datetime-local = 2024-02-29 15:15:15\n2024-date           = 2024-02-29\n",
            value:
                "{2000-date: date-local 2000-02-29, 2000-datetime: datetime 2000-02-29T15:15:15Z, 2000-datetime-local: datetime-local 2000-02-29T15:15:15, 2024-date: date-local 2024-02-29, 2024-datetime: datetime 2024-02-29T15:15:15Z, 2024-datetime-local: datetime-local 2024-02-29T15:15:15}"
        ),
        .init(
            name: "datetime/local-date",
            source: "bestdayever = 1987-07-05\n",
            value: "{bestdayever: date-local 1987-07-05}"
        ),
        .init(
            name: "datetime/local-time",
            source: "besttimeever = 17:45:00\nmilliseconds = 10:32:00.555\n",
            value: "{besttimeever: time-local 17:45:00, milliseconds: time-local 10:32:00.555}"
        ),
        .init(
            name: "datetime/local",
            source: "local = 1987-07-05T17:45:00\nmilli = 1977-12-21T10:32:00.555\nspace = 1987-07-05 17:45:00\n",
            value: "{local: datetime-local 1987-07-05T17:45:00, milli: datetime-local 1977-12-21T10:32:00.555, space: datetime-local 1987-07-05T17:45:00}"
        ),
        .init(
            name: "datetime/milliseconds",
            source: "utc1  = 1987-07-05T17:45:56.123Z\nutc2  = 1987-07-05T17:45:56.6Z\nwita1 = 1987-07-05T17:45:56.123+08:00\nwita2 = 1987-07-05T17:45:56.6+08:00\n",
            value: "{utc1: datetime 1987-07-05T17:45:56.123Z, utc2: datetime 1987-07-05T17:45:56.6Z, wita1: datetime 1987-07-05T17:45:56.123+08:00, wita2: datetime 1987-07-05T17:45:56.6+08:00}"
        ),
        .init(
            name: "datetime/no-seconds",
            source:
                "# Seconds are optional in date-time and time.\nwithout-seconds-1 = 13:37\nwithout-seconds-2 = 1979-05-27 07:32Z\nwithout-seconds-3 = 1979-05-27 07:32-07:00\nwithout-seconds-4 = 1979-05-27T07:32\n",
            value:
                "{without-seconds-1: time-local 13:37:00, without-seconds-2: datetime 1979-05-27T07:32:00Z, without-seconds-3: datetime 1979-05-27T07:32:00-07:00, without-seconds-4: datetime-local 1979-05-27T07:32:00}"
        ),
        .init(
            name: "datetime/timezone",
            source: "utc  = 1987-07-05T17:45:56Z\npdt  = 1987-07-05T17:45:56-05:00\nnzst = 1987-07-05T17:45:56+12:00\nnzdt = 1987-07-05T17:45:56+13:00  # DST\n",
            value: "{nzdt: datetime 1987-07-05T17:45:56+13:00, nzst: datetime 1987-07-05T17:45:56+12:00, pdt: datetime 1987-07-05T17:45:56-05:00, utc: datetime 1987-07-05T17:45:56Z}"
        ),
        .init(
            name: "empty-crlf",
            source: "\r\n",
            value: "{}"
        ),
        .init(
            name: "empty-lf",
            source: "\n",
            value: "{}"
        ),
        .init(
            name: "empty-nothing",
            source: "",
            value: "{}"
        ),
        .init(
            name: "empty-space",
            source: " ",
            value: "{}"
        ),
        .init(
            name: "empty-tab",
            source: "\t",
            value: "{}"
        ),
        .init(
            name: "example",
            source: "best-day-ever = 1987-07-05T17:45:00Z\n\n[numtheory]\nboring = false\nperfection = [6, 28, 496]\n",
            value: "{best-day-ever: datetime 1987-07-05T17:45:00Z, numtheory: {boring: boolean false, perfection: [integer 6, integer 28, integer 496]}}"
        ),
        .init(
            name: "float/exponent-upper",
            source:
                "# Both upper- and lower-case \"e\" is valid, so repeat the exponent.toml test with\n# upper-case.\nexp        = 3E2\npos-exp    = 3E+2\nneg-exp    = 3E-2\nzero-exp   = 3E0\nfrac       = 3.1E2\nneg        = -1E-1\nzero       = 0E2\nzero-plus = +0E2\n",
            value: "{exp: float 300.0, frac: float 310.0, neg: float -0.1, neg-exp: float 0.03, pos-exp: float 300.0, zero: float 0.0, zero-exp: float 3.0, zero-plus: float 0.0}"
        ),
        .init(
            name: "float/exponent",
            source:
                "# Please keep exponent-upper.toml in sync with this.\n\nexp       = 3e2\npos-exp   = 3e+2\nneg-exp   = 3e-2\nzero-exp  = 3e0\nfrac      = 3.1e2\nneg       = -1e-1\nzero      = 0e2\nzero-plus = +0e2\n",
            value: "{exp: float 300.0, frac: float 310.0, neg: float -0.1, neg-exp: float 0.03, pos-exp: float 300.0, zero: float 0.0, zero-exp: float 3.0, zero-plus: float 0.0}"
        ),
        .init(
            name: "float/float",
            source: "pi = 3.14\npospi = +3.14\nnegpi = -3.14\nzero-intpart = 0.123\nleading-zero-fractional = 0.0123\n",
            value: "{leading-zero-fractional: float 0.0123, negpi: float -3.14, pi: float 3.14, pospi: float 3.14, zero-intpart: float 0.123}"
        ),
        .init(
            name: "float/inf-and-nan",
            source:
                "# We don't encode +nan and -nan back with the signs; many languages don't\n# support a sign on NaN (it doesn't really make much sense).\nnan = nan\nnan_neg = -nan\nnan_plus = +nan\ninfinity = inf\ninfinity_neg = -inf\ninfinity_plus = +inf\n",
            value: "{infinity: float inf, infinity_neg: float -inf, infinity_plus: float inf, nan: float nan, nan_neg: float nan, nan_plus: float nan}"
        ),
        .init(
            name: "float/long",
            source: "longpi = 3.141592653589793\nneglongpi = -3.141592653589793\n",
            value: "{longpi: float 3.141592653589793, neglongpi: float -3.141592653589793}"
        ),
        .init(
            name: "float/max-int",
            source: "# Maximum and minimum safe natural numbers.\nmax_float =  9_007_199_254_740_991.0\nmin_float = -9_007_199_254_740_991.0\n",
            value: "{max_float: float 9007199254740991.0, min_float: float -9007199254740991.0}"
        ),
        .init(
            name: "float/underscore",
            source: "before = 3_141.5927\nafter = 3141.592_7\nexponent = 3e1_4\n",
            value: "{after: float 3141.5927, before: float 3141.5927, exponent: float 300000000000000.0}"
        ),
        .init(
            name: "float/zero",
            source: "zero = 0.0\nsigned-pos = +0.0\nsigned-neg = -0.0\nexponent = 0e0\nexponent-two-0 = 0e00\nexponent-signed-pos = +0e0\nexponent-signed-neg = -0e0\n",
            value: "{exponent: float 0.0, exponent-signed-neg: float -0.0, exponent-signed-pos: float 0.0, exponent-two-0: float 0.0, signed-neg: float -0.0, signed-pos: float 0.0, zero: float 0.0}"
        ),
        .init(
            name: "implicit-and-explicit-after",
            source: "[a.b.c]\nanswer = 42\n\n[a]\nbetter = 43\n",
            value: "{a: {b: {c: {answer: integer 42}}, better: integer 43}}"
        ),
        .init(
            name: "implicit-and-explicit-before",
            source: "[a]\nbetter = 43\n\n[a.b.c]\nanswer = 42\n",
            value: "{a: {b: {c: {answer: integer 42}}, better: integer 43}}"
        ),
        .init(
            name: "implicit-groups",
            source: "[a.b.c]\nanswer = 42\n",
            value: "{a: {b: {c: {answer: integer 42}}}}"
        ),
        .init(
            name: "inline-table/array-01",
            source:
                "arr = [ {'a'= 1}, {'a'= 2} ]\n\npeople = [{first_name = \"Bruce\", last_name = \"Springsteen\"},\n          {first_name = \"Eric\", last_name = \"Clapton\"},\n          {first_name = \"Bob\", last_name = \"Seger\"}]\n",
            value:
                "{arr: [{a: integer 1}, {a: integer 2}], people: [{first_name: 'Bruce', last_name: 'Springsteen'}, {first_name: 'Eric', last_name: 'Clapton'}, {first_name: 'Bob', last_name: 'Seger'}]}"
        ),
        .init(
            name: "inline-table/array-02",
            source: "# \"No newlines are allowed between the curly braces unless they are valid within\n# a value\"\n\na = { a = [\n]}\n",
            value: "{a: {a: []}}"
        ),
        .init(
            name: "inline-table/array-03",
            source: "b = { a = [\n\t\t1,\n\t\t2,\n\t], b = [\n\t\t3,\n\t\t4,\n\t]}\n",
            value: "{b: {a: [integer 1, integer 2], b: [integer 3, integer 4]}}"
        ),
        .init(
            name: "inline-table/bool",
            source: "a = {a = true, b = false}\n",
            value: "{a: {a: boolean true, b: boolean false}}"
        ),
        .init(
            name: "inline-table/empty",
            source:
                "empty1 = {}\nempty2 = { }\nempty_in_array = [ { not_empty = 1 }, {} ]\nempty_in_array2 = [{},{not_empty=1}]\nmany_empty = [{},{},{}]\nnested_empty = {\"empty\"={}}\nwith_cmt ={            }#nothing here\n",
            value:
                "{empty1: {}, empty2: {}, empty_in_array: [{not_empty: integer 1}, {}], empty_in_array2: [{}, {not_empty: integer 1}], many_empty: [{}, {}, {}], nested_empty: {empty: {}}, with_cmt: {}}"
        ),
        .init(
            name: "inline-table/end-in-bool",
            source: "black = { python=\">3.6\", version=\">=18.9b0\", allow_prereleases=true }\n",
            value: "{black: {allow_prereleases: boolean true, python: '>3.6', version: '>=18.9b0'}}"
        ),
        .init(
            name: "inline-table/inline-table",
            source:
                "name        = { first = \"Tom\", last = \"Preston-Werner\" }\npoint       = { x = 1, y = 2 }\nsimple      = { a = 1 }\nstr-key     = { \"a\" = 1 }\ntable-array = [{ \"a\" = 1 }, { \"b\" = 2 }]\n",
            value: "{name: {first: 'Tom', last: 'Preston-Werner'}, point: {x: integer 1, y: integer 2}, simple: {a: integer 1}, str-key: {a: integer 1}, table-array: [{a: integer 1}, {b: integer 2}]}"
        ),
        .init(
            name: "inline-table/key-dotted-01",
            source: "a = {   a.b  =  1   }\nb = {   \"a\".\"b\"  =  1   }\nc = {   a   .   b  =  1   }\nd = {   'a'   .   \"b\"  =  1   }\ne = {a.b=1}\n",
            value: "{a: {a: {b: integer 1}}, b: {a: {b: integer 1}}, c: {a: {b: integer 1}}, d: {a: {b: integer 1}}, e: {a: {b: integer 1}}}"
        ),
        .init(
            name: "inline-table/key-dotted-02",
            source: "many.dots.here.dot.dot.dot = {a.b.c = 1, a.b.d = 2}\n",
            value: "{many: {dots: {here: {dot: {dot: {dot: {a: {b: {c: integer 1, d: integer 2}}}}}}}}}"
        ),
        .init(
            name: "inline-table/key-dotted-03",
            source: "[tbl]\na.b.c = {d.e=1}\n\n[tbl.x]\na.b.c = {d.e=1}\n",
            value: "{tbl: {a: {b: {c: {d: {e: integer 1}}}}, x: {a: {b: {c: {d: {e: integer 1}}}}}}}"
        ),
        .init(
            name: "inline-table/key-dotted-04",
            source: "[[arr]]\nt = {a.b=1}\nT = {a.b=1}\n\n[[arr]]\nt = {a.b=2}\nT = {a.b=2}\n",
            value: "{arr: [{T: {a: {b: integer 1}}, t: {a: {b: integer 1}}}, {T: {a: {b: integer 2}}, t: {a: {b: integer 2}}}]}"
        ),
        .init(
            name: "inline-table/key-dotted-05",
            source: "arr-1 = [{a.b = 1}]\narr-2 = [\"str\", {a.b = 1}]\n\narr-3 = [{a.b = 1}, {a.b = 2}]\narr-4 = [\"str\", {a.b = 1}, {a.b = 2}]\n",
            value: "{arr-1: [{a: {b: integer 1}}], arr-2: ['str', {a: {b: integer 1}}], arr-3: [{a: {b: integer 1}}, {a: {b: integer 2}}], arr-4: ['str', {a: {b: integer 1}}, {a: {b: integer 2}}]}"
        ),
        .init(
            name: "inline-table/key-dotted-06",
            source: "top.dot.dot = [\n\t{dot.dot.dot = 1},\n\t{dot.dot.dot = 2},\n]\n",
            value: "{top: {dot: {dot: [{dot: {dot: {dot: integer 1}}}, {dot: {dot: {dot: integer 2}}}]}}}"
        ),
        .init(
            name: "inline-table/key-dotted-07",
            source: "arr = [\n\t{a.b = [{c.d = 1}]}\n]\n",
            value: "{arr: [{a: {b: [{c: {d: integer 1}}]}}]}"
        ),
        .init(
            name: "inline-table/multiline",
            source: "tbl_multiline = { a = 1, b = \"\"\"\nmultiline\n\"\"\", c = \"\"\"and yet\nanother line\"\"\", d = 4 }\n",
            value: "{tbl_multiline: {a: integer 1, b: 'multiline<a>', c: 'and<20>yet<a>another<20>line', d: integer 4}}"
        ),
        .init(
            name: "inline-table/nest",
            source:
                "tbl_tbl_empty = { tbl_0 = {} }\ntbl_tbl_val   = { tbl_1 = { one = 1 } }\ntbl_arr_tbl   = { arr_tbl = [ { one = 1 } ] }\narr_tbl_tbl   = [ { tbl = { one = 1 } } ]\n\n# Array-of-array-of-table is interesting because it can only\n# be represented in inline form.\narr_arr_tbl_empty = [ [ {} ] ]\narr_arr_tbl_val = [ [ { one = 1 } ] ]\narr_arr_tbls  = [ [ { one = 1 }, { two = 2 } ] ]\n",
            value:
                "{arr_arr_tbl_empty: [[{}]], arr_arr_tbl_val: [[{one: integer 1}]], arr_arr_tbls: [[{one: integer 1}, {two: integer 2}]], arr_tbl_tbl: [{tbl: {one: integer 1}}], tbl_arr_tbl: {arr_tbl: [{one: integer 1}]}, tbl_tbl_empty: {tbl_0: {}}, tbl_tbl_val: {tbl_1: {one: integer 1}}}"
        ),
        .init(
            name: "inline-table/newline-comment",
            source:
                "# Identical to newline.toml, but with comments that shouldn't affect the\n# results.\n\ntrailing-comma-1 = {#comment\n\t# comment\n\tc = 1,#comment\n\t#comment\n}#comment\ntrailing-comma-2 = { c = 1, }#comment\n\ntbl-1 = {#comment\n\thello = \"world\",#comment\n\t1     = 2,#comment\n\tarr   = [1,#comment\n\t         2,#comment\n\t         3,#comment\n\t        ],#comment\n\ttbl = {#comment\n\t\t k = 1,#comment\n\t}#comment\n}#comment\n\ntbl-2 = {#comment\n\tk = \"\"\"\n\tHello\n\t\"\"\"#comment\n}#comment\n",
            value:
                "{tbl-1: {1: integer 2, arr: [integer 1, integer 2, integer 3], hello: 'world', tbl: {k: integer 1}}, tbl-2: {k: '<9>Hello<a><9>'}, trailing-comma-1: {c: integer 1}, trailing-comma-2: {c: integer 1}}"
        ),
        .init(
            name: "inline-table/newline",
            source:
                "# TOML 1.1 supports newlines in inline tables and trailing commas.\n\ntrailing-comma-1 = {\n\tc = 1,\n}\ntrailing-comma-2 = { c = 1, }\n\ntbl-1 = {\n\thello = \"world\",\n\t1     = 2,\n\tarr   = [1,\n\t         2,\n\t         3,\n\t        ],\n\ttbl = {\n\t\t k = 1,\n\t}\n}\n\ntbl-2 = {\n\tk = \"\"\"\n\tHello\n\t\"\"\"\n}\n\nno-newline-before-brace = {\na = 1,\nb = 2}\n\nno-newline-before-brace-with-comma = {\na = 1,\nb = 2,}\n",
            value:
                "{no-newline-before-brace: {a: integer 1, b: integer 2}, no-newline-before-brace-with-comma: {a: integer 1, b: integer 2}, tbl-1: {1: integer 2, arr: [integer 1, integer 2, integer 3], hello: 'world', tbl: {k: integer 1}}, tbl-2: {k: '<9>Hello<a><9>'}, trailing-comma-1: {c: integer 1}, trailing-comma-2: {c: integer 1}}"
        ),
        .init(
            name: "inline-table/spaces",
            source:
                "# https://github.com/toml-lang/toml-test/issues/146\nclap-1 = { version = \"4\"  , features = [\"derive\", \"cargo\"] }\n\n# Contains some literal tabs!\nclap-2 = { version = \"4\"\t   \t,\t  \tfeatures = [   \"derive\" \t  ,  \t  \"cargo\"   ]   , nest   =   {  \t  \"a\"   =   'x'  , \t  'b'   = [ 1.5    ,   9.0  ]  }  }\n",
            value: "{clap-1: {features: ['derive', 'cargo'], version: '4'}, clap-2: {features: ['derive', 'cargo'], nest: {a: 'x', b: [float 1.5, float 9.0]}, version: '4'}}"
        ),
        .init(
            name: "integer/float64-max",
            source: "# Maximum and minimum safe float64 natural numbers. Mainly here for\n# -int-as-float.\nmax_int =  9_007_199_254_740_991\nmin_int = -9_007_199_254_740_991\n",
            value: "{max_int: integer 9007199254740991, min_int: integer -9007199254740991}"
        ),
        .init(
            name: "integer/integer",
            source: "answer = 42\nposanswer = +42\nneganswer = -42\nzero = 0\n",
            value: "{answer: integer 42, neganswer: integer -42, posanswer: integer 42, zero: integer 0}"
        ),
        .init(
            name: "integer/literals",
            source: "bin1 = 0b11010110\nbin2 = 0b1_0_1\n\noct1 = 0o01234567\noct2 = 0o755\noct3 = 0o7_6_5\n\nhex1 = 0xDEADBEEF\nhex2 = 0xdeadbeef\nhex3 = 0xdead_beef\nhex4 = 0x00987\n",
            value:
                "{bin1: integer 214, bin2: integer 5, hex1: integer 3735928559, hex2: integer 3735928559, hex3: integer 3735928559, hex4: integer 2439, oct1: integer 342391, oct2: integer 493, oct3: integer 501}"
        ),
        .init(
            name: "integer/long",
            source: "# int64 \"should\" be supported, but is not mandatory. It's fine to skip this\n# test.\nint64-max     = 9223372036854775807\nint64-max-neg = -9223372036854775808\n",
            value: "{int64-max: integer 9223372036854775807, int64-max-neg: integer -9223372036854775808}"
        ),
        .init(
            name: "integer/underscore",
            source: "kilo = 1_000\nx = 1_1_1_1\n",
            value: "{kilo: integer 1000, x: integer 1111}"
        ),
        .init(
            name: "integer/zero",
            source: "d1 = 0\nd2 = +0\nd3 = -0\n\nh1 = 0x0\nh2 = 0x00\nh3 = 0x00000\n\no1 = 0o0\na2 = 0o00\na3 = 0o00000\n\nb1 = 0b0\nb2 = 0b00\nb3 = 0b00000\n",
            value:
                "{a2: integer 0, a3: integer 0, b1: integer 0, b2: integer 0, b3: integer 0, d1: integer 0, d2: integer 0, d3: integer 0, h1: integer 0, h2: integer 0, h3: integer 0, o1: integer 0}"
        ),
        .init(
            name: "key/alphanum",
            source:
                "alpha = \"a\"\n123 = \"num\"\n000111 = \"leading\"\n10e3 = \"false float\"\none1two2 = \"mixed\"\nwith-dash = \"dashed\"\nunder_score = \"___\"\n34-11 = 23\n\n[2018_10]\n001 = 1\n\n[a-a-a]\n_ = false\n",
            value:
                "{000111: 'leading', 10e3: 'false<20>float', 123: 'num', 2018_10: {001: integer 1}, 34-11: integer 23, a-a-a: {_: boolean false}, alpha: 'a', one1two2: 'mixed', under_score: '___', with-dash: 'dashed'}"
        ),
        .init(
            name: "key/case-sensitive",
            source:
                "sectioN = \"NN\"\n\n[section]\nname = \"lower\"\nNAME = \"upper\"\nName = \"capitalized\"\n\n[Section]\nname = \"different section!!\"\n\"\u{3BC}\" = \"greek small letter mu\"\n\"\u{39C}\" = \"greek capital letter MU\"\nM = \"latin letter M\"\n\n",
            value:
                "{Section: {M: 'latin<20>letter<20>M', name: 'different<20>section!!', <39c>: 'greek<20>capital<20>letter<20>MU', <3bc>: 'greek<20>small<20>letter<20>mu'}, sectioN: 'NN', section: {NAME: 'upper', Name: 'capitalized', name: 'lower'}}"
        ),
        .init(
            name: "key/dotted-01",
            source: "name.first = \"Arthur\"\n\"name\".'last' = \"Dent\"\n\nmany.dots.dot.dot.dot = 42\n",
            value: "{many: {dots: {dot: {dot: {dot: integer 42}}}}, name: {first: 'Arthur', last: 'Dent'}}"
        ),
        .init(
            name: "key/dotted-02",
            source:
                "# Note: this file contains literal tab characters.\n\n# Space are ignored, and key parts can be quoted.\ncount.a       = 1\ncount . b     = 2\n\"count\".\"c\"   = 3\n\"count\" . \"d\" = 4\n'count'.'e'   = 5\n'count' . 'f' = 6\n\"count\".'g'   = 7\n\"count\" . 'h' = 8\ncount.'i'     = 9\ncount \t.\t 'j'\t   = 10\n\"count\".k     = 11\n\"count\" . l   = 12\n",
            value:
                "{count: {a: integer 1, b: integer 2, c: integer 3, d: integer 4, e: integer 5, f: integer 6, g: integer 7, h: integer 8, i: integer 9, j: integer 10, k: integer 11, l: integer 12}}"
        ),
        .init(
            name: "key/dotted-03",
            source: "top.key = 1\n\n[tbl]\na.b.c = 42.666\n\n[a.few.dots]\npolka.dot = \"again?\"\npolka.dance-with = \"Dot\"\n\n",
            value: "{a: {few: {dots: {polka: {dance-with: 'Dot', dot: 'again?'}}}}, tbl: {a: {b: {c: float 42.666}}}, top: {key: integer 1}}"
        ),
        .init(
            name: "key/dotted-04",
            source: "top.key = 1\n\n[[arr]]\na.b.c=1\na.b.d=2\n\n[[arr]]\na.b.c=3\na.b.d=4\n\n",
            value: "{arr: [{a: {b: {c: integer 1, d: integer 2}}}, {a: {b: {c: integer 3, d: integer 4}}}], top: {key: integer 1}}"
        ),
        .init(
            name: "key/dotted-empty",
            source: "''.x = \"empty.x\"\nx.\"\" = \"x.empty\"\n[a]\n\"\".'' = \"empty.empty\"\n",
            value: "{: {x: 'empty.x'}, a: {: {: 'empty.empty'}}, x: {: 'x.empty'}}"
        ),
        .init(
            name: "key/empty-01",
            source: "\"\" = \"blank\"\n",
            value: "{: 'blank'}"
        ),
        .init(
            name: "key/empty-02",
            source: "'' = \"blank\"\n",
            value: "{: 'blank'}"
        ),
        .init(
            name: "key/empty-03",
            source: "''=0\n",
            value: "{: integer 0}"
        ),
        .init(
            name: "key/empty-04",
            source: "tbl-1     = {\"\" = 1}\ntbl-2     = {\"\" = {\"\" = 1}}\narr-tbl-1 = [{\"\" = 2}]\narr-tbl-2 = [[{\"\" = 2}]]\n",
            value: "{arr-tbl-1: [{: integer 2}], arr-tbl-2: [[{: integer 2}]], tbl-1: {: integer 1}, tbl-2: {: {: integer 1}}}"
        ),
        .init(
            name: "key/empty-05",
            source:
                "tbl-1     = {\n\t\"\" = 1,\n}\ntbl-2 = {\n\t\"\" = {\n\t\t\"\" = 1,\n\t},\n}\narr-tbl-1 = [\n\t{\n\t\t\"\" = 2,\n\t},\n]\narr-tbl-2 = [\n\t[\n\t\t{\n\t\t\t\"\" = 2,\n\t\t},\n\t],\n]\n",
            value: "{arr-tbl-1: [{: integer 2}], arr-tbl-2: [[{: integer 2}]], tbl-1: {: integer 1}, tbl-2: {: {: integer 1}}}"
        ),
        .init(
            name: "key/equals-nospace",
            source: "answer=42\n",
            value: "{answer: integer 42}"
        ),
        .init(
            name: "key/escapes",
            source:
                "\"\\n\" = \"newline\"\n\"\\b\" = \"bell\"\n\"\\u00c0\" = \"latin capital letter A with grave\"\n\"\\\"\" = \"just a quote\"\n\n[\"backsp\\b\\b\"]\n\n[\"\\\"quoted\\\"\"]\nquote = true\n\n[\"a.b\".\"\\u00c0\"]\n",
            value:
                "{<8>: 'bell', <a>: 'newline', <22>: 'just<20>a<20>quote', <22>quoted<22>: {quote: boolean true}, a.b: {<c0>: {}}, backsp<8><8>: {}, <c0>: 'latin<20>capital<20>letter<20>A<20>with<20>grave'}"
        ),
        .init(
            name: "key/like-date",
            source:
                "# '-' is a valid character in keys: make a key that looks like a date.\n2001-02-03   = 1\n\"2001-02-04\" = 2\n'2001-02-05' = 3\n\n# Also include datetime and time for good measure; these need to be quoted as\n# ':' isn't a valid bare key.\n\"2001-02-06T15:16:17+01:00\" = 4\n\"2001-02-07T15:16:17\"       = 5\n\"15:16:17\"                  = 6\n\n# Dotted keys\na.2001-02-08 = 7\na.2001-02-09.2001-02-10 = 8\n2001-02-11.a.2001-02-12 = 9\n\n# Table names\n[2002-01-02]\nk = 10\n\n[2002-01-02.2024-01-03]\nk = 11\n\n[[2002-01-04]]\nk = 12\n",
            value:
                "{15:16:17: integer 6, 2001-02-03: integer 1, 2001-02-04: integer 2, 2001-02-05: integer 3, 2001-02-06T15:16:17+01:00: integer 4, 2001-02-07T15:16:17: integer 5, 2001-02-11: {a: {2001-02-12: integer 9}}, 2002-01-02: {2024-01-03: {k: integer 11}, k: integer 10}, 2002-01-04: [{k: integer 12}], a: {2001-02-08: integer 7, 2001-02-09: {2001-02-10: integer 8}}}"
        ),
        .init(
            name: "key/numeric-01",
            source: "1     = true\n",
            value: "{1: boolean true}"
        ),
        .init(
            name: "key/numeric-02",
            source: "1.2   = true\n",
            value: "{1: {2: boolean true}}"
        ),
        .init(
            name: "key/numeric-03",
            source: "0123  = true\n",
            value: "{0123: boolean true}"
        ),
        .init(
            name: "key/numeric-04",
            source: "01.23 = true\n",
            value: "{01: {23: boolean true}}"
        ),
        .init(
            name: "key/numeric-05",
            source: "23.01 = true\n",
            value: "{23: {01: boolean true}}"
        ),
        .init(
            name: "key/numeric-06",
            source: "-1    = true\n",
            value: "{-1: boolean true}"
        ),
        .init(
            name: "key/numeric-07",
            source: "-01   = true\n",
            value: "{-01: boolean true}"
        ),
        .init(
            name: "key/numeric-08",
            source: "1  = 'one'\n01 = 'zero one'\n",
            value: "{01: 'zero<20>one', 1: 'one'}"
        ),
        .init(
            name: "key/quoted-dots",
            source: "plain = 1\n\"with.dot\" = 2\n\n[plain_table]\nplain = 3\n\"with.dot\" = 4\n\n[table.withdot]\nplain = 5\n\"key.with.dots\" = 6\n\"escaped\\u002edot\" = 7\n",
            value:
                "{plain: integer 1, plain_table: {plain: integer 3, with.dot: integer 4}, table: {withdot: {escaped.dot: integer 7, key.with.dots: integer 6, plain: integer 5}}, with.dot: integer 2}"
        ),
        .init(
            name: "key/quoted-unicode",
            source:
                "\n\"\\u0000\" = \"null\"\n'\\u0000' = \"different key\"\n\"\\u0008 \\u000c \\U00000041 \\u007f \\u0080 \\u00ff \\ud7ff \\ue000 \\uffff \\U00010000 \\U0010ffff\" = \"escaped key\"\n\n\"~ \u{80} \u{FF} \u{D7FF} \u{E000} \u{FFFF} \u{10000} \u{10FFFF}\" = \"basic key\"\n'l ~ \u{80} \u{FF} \u{D7FF} \u{E000} \u{FFFF} \u{10000} \u{10FFFF}' = \"literal key\"\n",
            value:
                "{<0>: 'null', <8><20><c><20>A<20><7f><20><80><20><ff><20><d7ff><20><e000><20><ffff><20><10000><20><10ffff>: 'escaped<20>key', <5c>u0000: 'different<20>key', l<20>~<20><80><20><ff><20><d7ff><20><e000><20><ffff><20><10000><20><10ffff>: 'literal<20>key', ~<20><80><20><ff><20><d7ff><20><e000><20><ffff><20><10000><20><10ffff>: 'basic<20>key'}"
        ),
        .init(
            name: "key/space",
            source:
                "# Keep whitespace inside quotes keys at all positions.\n\"a b\"   = 1\n\" c d \" = 2\n\"  much \t\t  whitespace  \t\\n  \\r\\n  \" = 3\n\n[ \" tbl \" ]\n\"\\ttab\\ttab\\t\" = \"tab\"\n",
            value: "{<20><20>much<20><9><9><20><20>whitespace<20><20><9><a><20><20><d><a><20><20>: integer 3, <20>c<20>d<20>: integer 2, <20>tbl<20>: {<9>tab<9>tab<9>: 'tab'}, a<20>b: integer 1}"
        ),
        .init(
            name: "key/special-chars",
            source: "\"=~!@$^&*()_+-`1234567890[]|/?><.,;:'=\" = 1\n",
            value: "{=~!@$^&*()_+-`1234567890[]|/?><.,;:'=: integer 1}"
        ),
        .init(
            name: "key/special-word",
            source: "false = false\ntrue = 1\ninf = 100000000\nnan = \"ceci n'est pas un nombre\"\n\n",
            value: "{false: boolean false, inf: integer 100000000, nan: 'ceci<20>n'est<20>pas<20>un<20>nombre', true: integer 1}"
        ),
        .init(
            name: "key/start",
            source:
                "# Table and keys can start with any character; there is no requirement for it to\n# start with a letter.\n\n[-key]\n-key = 1\n\n[_key]\n_key = 2\n\n[1key]\n1key = 3\n\n[-]\n- = 4\n\n[_]\n_ = 5\n\n[1] \n1 = 6\n\n[---] \n--- = 7\n\n[___]\n___ = 8\n\n[111]\n111 = 9\n\n[inline]\n--- = {--- = 10, ___ = 11, 111 = 12}\n",
            value:
                "{-: {-: integer 4}, ---: {---: integer 7}, -key: {-key: integer 1}, 1: {1: integer 6}, 111: {111: integer 9}, 1key: {1key: integer 3}, _: {_: integer 5}, ___: {___: integer 8}, _key: {_key: integer 2}, inline: {---: {---: integer 10, 111: integer 12, ___: integer 11}}}"
        ),
        .init(
            name: "key/zero",
            source: "0=0\n",
            value: "{0: integer 0}"
        ),
        .init(
            name: "multibyte",
            source:
                "# Test multibyte throughout\n\n# T\u{E8}\u{1A8}\u{1AD} \u{192}\u{EF}\u{2113}\u{E8} \u{192}\u{F4}\u{159} T\u{D3}M\u{A3}\n# \u{D3}\u{F1}\u{2113}\u{A5} \u{1AD}\u{3BB}\u{EF}\u{1A8} \u{F4}\u{F1}\u{E8} \u{1AD}\u{159}\u{EF}\u{E8}\u{1A8} \u{1AD}\u{F4} \u{E8}\u{20A5}\u{FA}\u{2113}\u{E1}\u{1AD}\u{E8} \u{E1} T\u{D3}M\u{A3} \u{192}\u{EF}\u{2113}\u{E8} \u{3C9}\u{159}\u{EF}\u{1AD}\u{1AD}\u{E8}\u{F1} \u{3B2}\u{A5} \u{E1} \u{FA}\u{1A8}\u{E8}\u{159} \u{F4}\u{192} \u{1AD}\u{3BB}\u{E8} \u{199}\u{EF}\u{F1}\u{3B4} \u{F4}\u{192} \u{1A5}\u{E1}\u{159}\u{1A8}\u{E8}\u{159} \u{3C9}\u{159}\u{EF}\u{1AD}\u{E8}\u{159}\u{1A8} \u{1A5}\u{159}\u{F4}\u{3B2}\u{E1}\u{3B2}\u{2113}\u{A5} \u{3BB}\u{E1}\u{1AD}\u{E8}\n\n['\u{1D42D}\u{1D41B}\u{1D425}']\nstring = \"\u{1D4FC}\u{1D4FD}\u{1D4FB}\u{1D4F2}\u{1D4F7}\u{1D4F0} - #\"          # \" \u{1D4FC}\u{1D4FD}\u{1D4FB}\u{1D4F2}\u{1D4F7}\u{1D4F0}\n\t['\u{1D42D}\u{1D41B}\u{1D425}'.sub]\n\t'\u{1D552}\u{1D563}\u{1D563}\u{1D552}\u{1D56A}' = [ \"] \", \" # \"]      # ] \u{1D4EA}\u{1D4FB}\u{1D4FB}\u{1D4EA}\u{1D502}\n\t'\u{1D552}\u{1D563}\u{1D563}\u{1D552}\u{1D56A}\u{1D7DA}' = [ \"T\u{E8}\u{1A8}\u{1AD} #11 ]\u{1A5}\u{159}\u{F4}\u{1B2}\u{E8}\u{3B4} \u{1AD}\u{3BB}\u{E1}\u{1AD}\", \"\u{C9}\u{436}\u{1A5}\u{E8}\u{159}\u{EF}\u{20A5}\u{E8}\u{F1}\u{1AD} #9 \u{3C9}\u{E1}\u{1A8} \u{E1} \u{1A8}\u{FA}\u{E7}\u{E7}\u{E8}\u{1A8}\u{1A8}\" ]\n\t# \u{DD}\u{F4}\u{FA} \u{3B4}\u{EF}\u{3B4}\u{F1}'\u{1AD} \u{1AD}\u{3BB}\u{EF}\u{F1}\u{199} \u{EF}\u{1AD}'\u{3B4} \u{E1}\u{1A8} \u{E8}\u{E1}\u{1A8}\u{A5} \u{E1}\u{1A8} \u{E7}\u{3BB}\u{FA}\u{E7}\u{199}\u{EF}\u{F1}\u{3F1} \u{F4}\u{FA}\u{1AD} \u{1AD}\u{3BB}\u{E8} \u{2113}\u{E1}\u{1A8}\u{1AD} #, \u{3B4}\u{EF}\u{3B4} \u{A5}\u{F4}\u{FA}?\n\tanother_test_string = \"\u{A7}\u{E1}\u{20A5}\u{E8} \u{1AD}\u{3BB}\u{EF}\u{F1}\u{3F1}, \u{3B2}\u{FA}\u{1AD} \u{3C9}\u{EF}\u{1AD}\u{3BB} \u{E1} \u{1A8}\u{1AD}\u{159}\u{EF}\u{F1}\u{3F1} #\"\n\tescapes = \" \u{C2}\u{F1}\u{3B4} \u{3C9}\u{3BB}\u{E8}\u{F1} \\\"'\u{1A8} \u{E1}\u{159}\u{E8} \u{EF}\u{F1} \u{1AD}\u{3BB}\u{E8} \u{1A8}\u{1AD}\u{159}\u{EF}\u{F1}\u{3F1}, \u{E1}\u{2113}\u{F4}\u{F1}\u{3F1} \u{3C9}\u{EF}\u{1AD}\u{3BB} # \\\"\"   # \"\u{E1}\u{F1}\u{3B4} \u{E7}\u{F4}\u{20A5}\u{20A5}\u{E8}\u{F1}\u{1AD}\u{1A8} \u{E1}\u{159}\u{E8} \u{1AD}\u{3BB}\u{E8}\u{159}\u{E8} \u{1AD}\u{F4}\u{F4}\"\n\t# T\u{3BB}\u{EF}\u{F1}\u{3F1}\u{1A8} \u{3C9}\u{EF}\u{2113}\u{2113} \u{3F1}\u{E8}\u{1AD} \u{3BB}\u{E1}\u{159}\u{3B4}\u{E8}\u{159}\n\t\t['\u{1D42D}\u{1D41B}\u{1D425}'.sub.\"\u{3B2}\u{EF}\u{1AD}#\"]\n\t\t\"\u{3C9}\u{3BB}\u{E1}\u{1AD}?\" = \"\u{DD}\u{F4}\u{FA} \u{3B4}\u{F4}\u{F1}'\u{1AD} \u{1AD}\u{3BB}\u{EF}\u{F1}\u{199} \u{1A8}\u{F4}\u{20A5}\u{E8} \u{FA}\u{1A8}\u{E8}\u{159} \u{3C9}\u{F4}\u{F1}'\u{1AD} \u{3B4}\u{F4} \u{1AD}\u{3BB}\u{E1}\u{1AD}?\"\n\t\tmulti_line_array = [\n\t\t\t\"]\",\n\t\t\t# ] \u{D3}\u{3BB} \u{A5}\u{E8}\u{1A8} \u{CC} \u{3B4}\u{EF}\u{3B4}\n\t\t\t]\n",
            value:
                "{<1d42d><1d41b><1d425>: {string: '<1d4fc><1d4fd><1d4fb><1d4f2><1d4f7><1d4f0><20>-<20>#', sub: {another_test_string: '<a7><e1><20a5><e8><20><1ad><3bb><ef><f1><3f1>,<20><3b2><fa><1ad><20><3c9><ef><1ad><3bb><20><e1><20><1a8><1ad><159><ef><f1><3f1><20>#', escapes: '<20><c2><f1><3b4><20><3c9><3bb><e8><f1><20><22>'<1a8><20><e1><159><e8><20><ef><f1><20><1ad><3bb><e8><20><1a8><1ad><159><ef><f1><3f1>,<20><e1><2113><f4><f1><3f1><20><3c9><ef><1ad><3bb><20>#<20><22>', <3b2><ef><1ad>#: {multi_line_array: [']'], <3c9><3bb><e1><1ad>?: '<dd><f4><fa><20><3b4><f4><f1>'<1ad><20><1ad><3bb><ef><f1><199><20><1a8><f4><20a5><e8><20><fa><1a8><e8><159><20><3c9><f4><f1>'<1ad><20><3b4><f4><20><1ad><3bb><e1><1ad>?'}, <1d552><1d563><1d563><1d552><1d56a>: [']<20>', '<20>#<20>'], <1d552><1d563><1d563><1d552><1d56a><1d7da>: ['T<e8><1a8><1ad><20>#11<20>]<1a5><159><f4><1b2><e8><3b4><20><1ad><3bb><e1><1ad>', '<c9><436><1a5><e8><159><ef><20a5><e8><f1><1ad><20>#9<20><3c9><e1><1a8><20><e1><20><1a8><fa><e7><e7><e8><1a8><1a8>']}}}"
        ),
        .init(
            name: "newline-crlf",
            source: "os = \"DOS\"\r\nnewline = \"crlf\"\r\n",
            value: "{newline: 'crlf', os: 'DOS'}"
        ),
        .init(
            name: "newline-lf",
            source: "os = \"unix\"\nnewline = \"lf\"\n",
            value: "{newline: 'lf', os: 'unix'}"
        ),
        .init(
            name: "spec-1.0.0/array-0",
            source:
                "integers = [ 1, 2, 3 ]\ncolors = [ \"red\", \"yellow\", \"green\" ]\nnested_arrays_of_ints = [ [ 1, 2 ], [3, 4, 5] ]\nnested_mixed_array = [ [ 1, 2 ], [\"a\", \"b\", \"c\"] ]\nstring_array = [ \"all\", 'strings', \"\"\"are the same\"\"\", '''type''' ]\n\n# Mixed-type arrays are allowed\nnumbers = [ 0.1, 0.2, 0.5, 1, 2, 5 ]\ncontributors = [\n  \"Foo Bar <foo@example.com>\",\n  { name = \"Baz Qux\", email = \"bazqux@example.com\", url = \"https://example.com/bazqux\" }\n]\n",
            value:
                "{colors: ['red', 'yellow', 'green'], contributors: ['Foo<20>Bar<20><foo@example.com>', {email: 'bazqux@example.com', name: 'Baz<20>Qux', url: 'https://example.com/bazqux'}], integers: [integer 1, integer 2, integer 3], nested_arrays_of_ints: [[integer 1, integer 2], [integer 3, integer 4, integer 5]], nested_mixed_array: [[integer 1, integer 2], ['a', 'b', 'c']], numbers: [float 0.1, float 0.2, float 0.5, integer 1, integer 2, integer 5], string_array: ['all', 'strings', 'are<20>the<20>same', 'type']}"
        ),
        .init(
            name: "spec-1.0.0/array-1",
            source: "integers2 = [\n  1, 2, 3\n]\n\nintegers3 = [\n  1,\n  2, # this is ok\n]\n",
            value: "{integers2: [integer 1, integer 2, integer 3], integers3: [integer 1, integer 2]}"
        ),
        .init(
            name: "spec-1.0.0/array-of-tables-0",
            source: "[[products]]\nname = \"Hammer\"\nsku = 738594937\n\n[[products]]  # empty table within the array\n\n[[products]]\nname = \"Nail\"\nsku = 284758393\n\ncolor = \"gray\"\n",
            value: "{products: [{name: 'Hammer', sku: integer 738594937}, {}, {color: 'gray', name: 'Nail', sku: integer 284758393}]}"
        ),
        .init(
            name: "spec-1.0.0/array-of-tables-1",
            source:
                "[[fruits]]\nname = \"apple\"\n\n[fruits.physical]  # subtable\ncolor = \"red\"\nshape = \"round\"\n\n[[fruits.varieties]]  # nested array of tables\nname = \"red delicious\"\n\n[[fruits.varieties]]\nname = \"granny smith\"\n\n\n[[fruits]]\nname = \"banana\"\n\n[[fruits.varieties]]\nname = \"plantain\"\n",
            value:
                "{fruits: [{name: 'apple', physical: {color: 'red', shape: 'round'}, varieties: [{name: 'red<20>delicious'}, {name: 'granny<20>smith'}]}, {name: 'banana', varieties: [{name: 'plantain'}]}]}"
        ),
        .init(
            name: "spec-1.0.0/array-of-tables-2",
            source: "points = [ { x = 1, y = 2, z = 3 },\n           { x = 7, y = 8, z = 9 },\n           { x = 2, y = 4, z = 8 } ]\n",
            value: "{points: [{x: integer 1, y: integer 2, z: integer 3}, {x: integer 7, y: integer 8, z: integer 9}, {x: integer 2, y: integer 4, z: integer 8}]}"
        ),
        .init(
            name: "spec-1.0.0/boolean-0",
            source: "bool1 = true\nbool2 = false\n",
            value: "{bool1: boolean true, bool2: boolean false}"
        ),
        .init(
            name: "spec-1.0.0/comment-0",
            source: "# This is a full-line comment\nkey = \"value\"  # This is a comment at the end of a line\nanother = \"# This is not a comment\"\n",
            value: "{another: '#<20>This<20>is<20>not<20>a<20>comment', key: 'value'}"
        ),
        .init(
            name: "spec-1.0.0/float-0",
            source: "# fractional\nflt1 = +1.0\nflt2 = 3.1415\nflt3 = -0.01\n\n# exponent\nflt4 = 5e+22\nflt5 = 1e06\nflt6 = -2E-2\n\n# both\nflt7 = 6.626e-34\n",
            value: "{flt1: float 1.0, flt2: float 3.1415, flt3: float -0.01, flt4: float 5e+22, flt5: float 1000000.0, flt6: float -0.02, flt7: float 6.626e-34}"
        ),
        .init(
            name: "spec-1.0.0/float-1",
            source: "flt8 = 224_617.445_991_228\n",
            value: "{flt8: float 224617.445991228}"
        ),
        .init(
            name: "spec-1.0.0/float-2",
            source:
                "# infinity\nsf1 = inf  # positive infinity\nsf2 = +inf # positive infinity\nsf3 = -inf # negative infinity\n\n# not a number\nsf4 = nan  # actual sNaN/qNaN encoding is implementation-specific\nsf5 = +nan # same as `nan`\nsf6 = -nan # valid, actual encoding is implementation-specific\n",
            value: "{sf1: float inf, sf2: float inf, sf3: float -inf, sf4: float nan, sf5: float nan, sf6: float nan}"
        ),
        .init(
            name: "spec-1.0.0/inline-table-0",
            source: "name = { first = \"Tom\", last = \"Preston-Werner\" }\npoint = { x = 1, y = 2 }\nanimal = { type.name = \"pug\" }\n",
            value: "{animal: {type: {name: 'pug'}}, name: {first: 'Tom', last: 'Preston-Werner'}, point: {x: integer 1, y: integer 2}}"
        ),
        .init(
            name: "spec-1.0.0/inline-table-1",
            source: "[name]\nfirst = \"Tom\"\nlast = \"Preston-Werner\"\n\n[point]\nx = 1\ny = 2\n\n[animal]\ntype.name = \"pug\"\n",
            value: "{animal: {type: {name: 'pug'}}, name: {first: 'Tom', last: 'Preston-Werner'}, point: {x: integer 1, y: integer 2}}"
        ),
        .init(
            name: "spec-1.0.0/inline-table-2",
            source: "[product]\ntype = { name = \"Nail\" }\n# type.edible = false  # INVALID\n",
            value: "{product: {type: {name: 'Nail'}}}"
        ),
        .init(
            name: "spec-1.0.0/inline-table-3",
            source: "[product]\ntype.name = \"Nail\"\n# type = { edible = false }  # INVALID\n",
            value: "{product: {type: {name: 'Nail'}}}"
        ),
        .init(
            name: "spec-1.0.0/integer-0",
            source: "int1 = +99\nint2 = 42\nint3 = 0\nint4 = -17\n",
            value: "{int1: integer 99, int2: integer 42, int3: integer 0, int4: integer -17}"
        ),
        .init(
            name: "spec-1.0.0/integer-1",
            source: "int5 = 1_000\nint6 = 5_349_221\nint7 = 53_49_221  # Indian number system grouping\nint8 = 1_2_3_4_5  # VALID but discouraged\n",
            value: "{int5: integer 1000, int6: integer 5349221, int7: integer 5349221, int8: integer 12345}"
        ),
        .init(
            name: "spec-1.0.0/integer-2",
            source:
                "# hexadecimal with prefix `0x`\nhex1 = 0xDEADBEEF\nhex2 = 0xdeadbeef\nhex3 = 0xdead_beef\n\n# octal with prefix `0o`\noct1 = 0o01234567\noct2 = 0o755 # useful for Unix file permissions\n\n# binary with prefix `0b`\nbin1 = 0b11010110\n",
            value: "{bin1: integer 214, hex1: integer 3735928559, hex2: integer 3735928559, hex3: integer 3735928559, oct1: integer 342391, oct2: integer 493}"
        ),
        .init(
            name: "spec-1.0.0/key-value-pair-0",
            source: "key = \"value\"\n",
            value: "{key: 'value'}"
        ),
        .init(
            name: "spec-1.0.0/keys-0",
            source: "key = \"value\"\nbare_key = \"value\"\nbare-key = \"value\"\n1234 = \"value\"\n",
            value: "{1234: 'value', bare-key: 'value', bare_key: 'value', key: 'value'}"
        ),
        .init(
            name: "spec-1.0.0/keys-1",
            source: "\"127.0.0.1\" = \"value\"\n\"character encoding\" = \"value\"\n\"\u{28E}\u{1DD}\u{29E}\" = \"value\"\n'key2' = \"value\"\n'quoted \"value\"' = \"value\"\n",
            value: "{127.0.0.1: 'value', character<20>encoding: 'value', key2: 'value', quoted<20><22>value<22>: 'value', <28e><1dd><29e>: 'value'}"
        ),
        .init(
            name: "spec-1.0.0/keys-3",
            source: "name = \"Orange\"\nphysical.color = \"orange\"\nphysical.shape = \"round\"\nsite.\"google.com\" = true\n",
            value: "{name: 'Orange', physical: {color: 'orange', shape: 'round'}, site: {google.com: boolean true}}"
        ),
        .init(
            name: "spec-1.0.0/keys-4",
            source: "fruit.name = \"banana\"     # this is best practice\nfruit. color = \"yellow\"    # same as fruit.color\nfruit . flavor = \"banana\"   # same as fruit.flavor\n",
            value: "{fruit: {color: 'yellow', flavor: 'banana', name: 'banana'}}"
        ),
        .init(
            name: "spec-1.0.0/keys-5",
            source:
                "# VALID BUT DISCOURAGED\n\napple.type = \"fruit\"\norange.type = \"fruit\"\n\napple.skin = \"thin\"\norange.skin = \"thick\"\n\napple.color = \"red\"\norange.color = \"orange\"\n",
            value: "{apple: {color: 'red', skin: 'thin', type: 'fruit'}, orange: {color: 'orange', skin: 'thick', type: 'fruit'}}"
        ),
        .init(
            name: "spec-1.0.0/keys-6",
            source: "# RECOMMENDED\n\napple.type = \"fruit\"\napple.skin = \"thin\"\napple.color = \"red\"\n\norange.type = \"fruit\"\norange.skin = \"thick\"\norange.color = \"orange\"\n",
            value: "{apple: {color: 'red', skin: 'thin', type: 'fruit'}, orange: {color: 'orange', skin: 'thick', type: 'fruit'}}"
        ),
        .init(
            name: "spec-1.0.0/keys-7",
            source: "3.14159 = \"pi\"\n",
            value: "{3: {14159: 'pi'}}"
        ),
        .init(
            name: "spec-1.0.0/local-date-0",
            source: "ld1 = 1979-05-27\n",
            value: "{ld1: date-local 1979-05-27}"
        ),
        .init(
            name: "spec-1.0.0/local-date-time-0",
            source: "ldt1 = 1979-05-27T07:32:00\nldt2 = 1979-05-27T00:32:00.999\n",
            value: "{ldt1: datetime-local 1979-05-27T07:32:00, ldt2: datetime-local 1979-05-27T00:32:00.999}"
        ),
        .init(
            name: "spec-1.0.0/local-time-0",
            source: "lt1 = 07:32:00\nlt2 = 00:32:00.999\n",
            value: "{lt1: time-local 07:32:00, lt2: time-local 00:32:00.999}"
        ),
        .init(
            name: "spec-1.0.0/offset-date-time-0",
            source: "odt1 = 1979-05-27T07:32:00Z\nodt2 = 1979-05-27T00:32:00-07:00\nodt3 = 1979-05-27T00:32:00.999-07:00\n",
            value: "{odt1: datetime 1979-05-27T07:32:00Z, odt2: datetime 1979-05-27T00:32:00-07:00, odt3: datetime 1979-05-27T00:32:00.999-07:00}"
        ),
        .init(
            name: "spec-1.0.0/offset-date-time-1",
            source: "odt4 = 1979-05-27 07:32:00Z\n",
            value: "{odt4: datetime 1979-05-27T07:32:00Z}"
        ),
        .init(
            name: "spec-1.0.0/string-0",
            source: "str = \"I'm a string. \\\"You can quote me\\\". Name\\tJos\\u00E9\\nLocation\\tSF.\"\n",
            value: "{str: 'I'm<20>a<20>string.<20><22>You<20>can<20>quote<20>me<22>.<20>Name<9>Jos<e9><a>Location<9>SF.'}"
        ),
        .init(
            name: "spec-1.0.0/string-1",
            source: "str1 = \"\"\"\nRoses are red\nViolets are blue\"\"\"\n",
            value: "{str1: 'Roses<20>are<20>red<a>Violets<20>are<20>blue'}"
        ),
        .init(
            name: "spec-1.0.0/string-2",
            source:
                "# On a Unix system, the above multi-line string will most likely be the same as:\nstr2 = \"Roses are red\\nViolets are blue\"\n\n# On a Windows system, it will most likely be equivalent to:\nstr3 = \"Roses are red\\r\\nViolets are blue\"\n",
            value: "{str2: 'Roses<20>are<20>red<a>Violets<20>are<20>blue', str3: 'Roses<20>are<20>red<d><a>Violets<20>are<20>blue'}"
        ),
        .init(
            name: "spec-1.0.0/string-3",
            source:
                "# The following strings are byte-for-byte equivalent:\nstr1 = \"The quick brown fox jumps over the lazy dog.\"\n\nstr2 = \"\"\"\nThe quick brown \\\n\n\n  fox jumps over \\\n    the lazy dog.\"\"\"\n\nstr3 = \"\"\"\\\n       The quick brown \\\n       fox jumps over \\\n       the lazy dog.\\\n       \"\"\"\n",
            value:
                "{str1: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.', str2: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.', str3: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.'}"
        ),
        .init(
            name: "spec-1.0.0/string-4",
            source:
                "str4 = \"\"\"Here are two quotation marks: \"\". Simple enough.\"\"\"\n# str5 = \"\"\"Here are three quotation marks: \"\"\".\"\"\"  # INVALID\nstr5 = \"\"\"Here are three quotation marks: \"\"\\\".\"\"\"\nstr6 = \"\"\"Here are fifteen quotation marks: \"\"\\\"\"\"\\\"\"\"\\\"\"\"\\\"\"\"\\\".\"\"\"\n\n# \"This,\" she said, \"is just a pointless statement.\"\nstr7 = \"\"\"\"This,\" she said, \"is just a pointless statement.\"\"\"\"\n",
            value:
                "{str4: 'Here<20>are<20>two<20>quotation<20>marks:<20><22><22>.<20>Simple<20>enough.', str5: 'Here<20>are<20>three<20>quotation<20>marks:<20><22><22><22>.', str6: 'Here<20>are<20>fifteen<20>quotation<20>marks:<20><22><22><22><22><22><22><22><22><22><22><22><22><22><22><22>.', str7: '<22>This,<22><20>she<20>said,<20><22>is<20>just<20>a<20>pointless<20>statement.<22>'}"
        ),
        .init(
            name: "spec-1.0.0/string-5",
            source:
                "# What you see is what you get.\nwinpath  = 'C:\\Users\\nodejs\\templates'\nwinpath2 = '\\\\ServerX\\admin$\\system32\\'\nquoted   = 'Tom \"Dubs\" Preston-Werner'\nregex    = '<\\i\\c*\\s*>'\n",
            value:
                "{quoted: 'Tom<20><22>Dubs<22><20>Preston-Werner', regex: '<<5c>i<5c>c*<5c>s*>', winpath: 'C:<5c>Users<5c>nodejs<5c>templates', winpath2: '<5c><5c>ServerX<5c>admin$<5c>system32<5c>'}"
        ),
        .init(
            name: "spec-1.0.0/string-6",
            source: "regex2 = '''I [dw]on't need \\d{2} apples'''\nlines  = '''\nThe first newline is\ntrimmed in raw strings.\n   All other whitespace\n   is preserved.\n'''\n",
            value:
                "{lines: 'The<20>first<20>newline<20>is<a>trimmed<20>in<20>raw<20>strings.<a><20><20><20>All<20>other<20>whitespace<a><20><20><20>is<20>preserved.<a>', regex2: 'I<20>[dw]on't<20>need<20><5c>d{2}<20>apples'}"
        ),
        .init(
            name: "spec-1.0.0/string-7",
            source:
                "quot15 = '''Here are fifteen quotation marks: \"\"\"\"\"\"\"\"\"\"\"\"\"\"\"'''\n\n# apos15 = '''Here are fifteen apostrophes: ''''''''''''''''''  # INVALID\napos15 = \"Here are fifteen apostrophes: '''''''''''''''\"\n\n# 'That,' she said, 'is still pointless.'\nstr = ''''That,' she said, 'is still pointless.''''\n",
            value:
                "{apos15: 'Here<20>are<20>fifteen<20>apostrophes:<20>'''''''''''''''', quot15: 'Here<20>are<20>fifteen<20>quotation<20>marks:<20><22><22><22><22><22><22><22><22><22><22><22><22><22><22><22>', str: ''That,'<20>she<20>said,<20>'is<20>still<20>pointless.''}"
        ),
        .init(
            name: "spec-1.0.0/table-0",
            source: "[table]\n",
            value: "{table: {}}"
        ),
        .init(
            name: "spec-1.0.0/table-1",
            source: "[table-1]\nkey1 = \"some string\"\nkey2 = 123\n\n[table-2]\nkey1 = \"another string\"\nkey2 = 456\n",
            value: "{table-1: {key1: 'some<20>string', key2: integer 123}, table-2: {key1: 'another<20>string', key2: integer 456}}"
        ),
        .init(
            name: "spec-1.0.0/table-2",
            source: "[dog.\"tater.man\"]\ntype.name = \"pug\"\n",
            value: "{dog: {tater.man: {type: {name: 'pug'}}}}"
        ),
        .init(
            name: "spec-1.0.0/table-3",
            source:
                "[a.b.c]            # this is best practice\n[ d.e.f ]          # same as [d.e.f]\n[ g .  h  . i ]    # same as [g.h.i]\n[ j . \"\u{29E}\" . 'l' ]  # same as [j.\"\u{29E}\".'l']\n",
            value: "{a: {b: {c: {}}}, d: {e: {f: {}}}, g: {h: {i: {}}}, j: {<29e>: {l: {}}}}"
        ),
        .init(
            name: "spec-1.0.0/table-4",
            source: "# [x] you\n# [x.y] don't\n# [x.y.z] need these\n[x.y.z.w] # for this to work\n\n[x] # defining a super-table afterward is ok\n",
            value: "{x: {y: {z: {w: {}}}}}"
        ),
        .init(
            name: "spec-1.0.0/table-5",
            source: "# VALID BUT DISCOURAGED\n[fruit.apple]\n[animal]\n[fruit.orange]\n",
            value: "{animal: {}, fruit: {apple: {}, orange: {}}}"
        ),
        .init(
            name: "spec-1.0.0/table-6",
            source: "# RECOMMENDED\n[fruit.apple]\n[fruit.orange]\n[animal]\n",
            value: "{animal: {}, fruit: {apple: {}, orange: {}}}"
        ),
        .init(
            name: "spec-1.0.0/table-7",
            source: "# Top-level table begins.\nname = \"Fido\"\nbreed = \"pug\"\n\n# Top-level table ends.\n[owner]\nname = \"Regina Dogman\"\nmember_since = 1999-08-04\n",
            value: "{breed: 'pug', name: 'Fido', owner: {member_since: date-local 1999-08-04, name: 'Regina<20>Dogman'}}"
        ),
        .init(
            name: "spec-1.0.0/table-8",
            source:
                "fruit.apple.color = \"red\"\n# Defines a table named fruit\n# Defines a table named fruit.apple\n\nfruit.apple.taste.sweet = true\n# Defines a table named fruit.apple.taste\n# fruit and fruit.apple were already created\n",
            value: "{fruit: {apple: {color: 'red', taste: {sweet: boolean true}}}}"
        ),
        .init(
            name: "spec-1.0.0/table-9",
            source:
                "[fruit]\napple.color = \"red\"\napple.taste.sweet = true\n\n# [fruit.apple]  # INVALID\n# [fruit.apple.taste]  # INVALID\n\n[fruit.apple.texture]  # you can add sub-tables\nsmooth = true\n",
            value: "{fruit: {apple: {color: 'red', taste: {sweet: boolean true}, texture: {smooth: boolean true}}}}"
        ),
        .init(
            name: "spec-1.1.0/common-0",
            source: "# This is a full-line comment\nkey = \"value\"  # This is a comment at the end of a line\nanother = \"# This is not a comment\"\n",
            value: "{another: '#<20>This<20>is<20>not<20>a<20>comment', key: 'value'}"
        ),
        .init(
            name: "spec-1.1.0/common-1",
            source: "key = \"value\"\n",
            value: "{key: 'value'}"
        ),
        .init(
            name: "spec-1.1.0/common-10",
            source: "# RECOMMENDED\n\napple.type = \"fruit\"\napple.skin = \"thin\"\napple.color = \"red\"\n\norange.type = \"fruit\"\norange.skin = \"thick\"\norange.color = \"orange\"\n",
            value: "{apple: {color: 'red', skin: 'thin', type: 'fruit'}, orange: {color: 'orange', skin: 'thick', type: 'fruit'}}"
        ),
        .init(
            name: "spec-1.1.0/common-11",
            source: "3.14159 = \"pi\"\n",
            value: "{3: {14159: 'pi'}}"
        ),
        .init(
            name: "spec-1.1.0/common-12",
            source: "str = \"I'm a string. \\\"You can quote me\\\". Name\\tJos\\xE9\\nLocation\\tSF.\"\n",
            value: "{str: 'I'm<20>a<20>string.<20><22>You<20>can<20>quote<20>me<22>.<20>Name<9>Jos<e9><a>Location<9>SF.'}"
        ),
        .init(
            name: "spec-1.1.0/common-13",
            source: "str1 = \"\"\"\nRoses are red\nViolets are blue\"\"\"\n",
            value: "{str1: 'Roses<20>are<20>red<a>Violets<20>are<20>blue'}"
        ),
        .init(
            name: "spec-1.1.0/common-14",
            source:
                "# On a Unix system, the above multi-line string will most likely be the same as:\nstr2 = \"Roses are red\\nViolets are blue\"\n\n# On a Windows system, it will most likely be equivalent to:\nstr3 = \"Roses are red\\r\\nViolets are blue\"\n",
            value: "{str2: 'Roses<20>are<20>red<a>Violets<20>are<20>blue', str3: 'Roses<20>are<20>red<d><a>Violets<20>are<20>blue'}"
        ),
        .init(
            name: "spec-1.1.0/common-15",
            source:
                "# The following strings are byte-for-byte equivalent:\nstr1 = \"The quick brown fox jumps over the lazy dog.\"\n\nstr2 = \"\"\"\nThe quick brown \\\n\n\n  fox jumps over \\\n    the lazy dog.\"\"\"\n\nstr3 = \"\"\"\\\n       The quick brown \\\n       fox jumps over \\\n       the lazy dog.\\\n       \"\"\"\n",
            value:
                "{str1: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.', str2: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.', str3: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.'}"
        ),
        .init(
            name: "spec-1.1.0/common-16",
            source:
                "str4 = \"\"\"Here are two quotation marks: \"\". Simple enough.\"\"\"\n# str5 = \"\"\"Here are three quotation marks: \"\"\".\"\"\"  # INVALID\nstr5 = \"\"\"Here are three quotation marks: \"\"\\\".\"\"\"\nstr6 = \"\"\"Here are fifteen quotation marks: \"\"\\\"\"\"\\\"\"\"\\\"\"\"\\\"\"\"\\\".\"\"\"\n\n# \"This,\" she said, \"is just a pointless statement.\"\nstr7 = \"\"\"\"This,\" she said, \"is just a pointless statement.\"\"\"\"\n",
            value:
                "{str4: 'Here<20>are<20>two<20>quotation<20>marks:<20><22><22>.<20>Simple<20>enough.', str5: 'Here<20>are<20>three<20>quotation<20>marks:<20><22><22><22>.', str6: 'Here<20>are<20>fifteen<20>quotation<20>marks:<20><22><22><22><22><22><22><22><22><22><22><22><22><22><22><22>.', str7: '<22>This,<22><20>she<20>said,<20><22>is<20>just<20>a<20>pointless<20>statement.<22>'}"
        ),
        .init(
            name: "spec-1.1.0/common-17",
            source:
                "# What you see is what you get.\nwinpath  = 'C:\\Users\\nodejs\\templates'\nwinpath2 = '\\\\ServerX\\admin$\\system32\\'\nquoted   = 'Tom \"Dubs\" Preston-Werner'\nregex    = '<\\i\\c*\\s*>'\n",
            value:
                "{quoted: 'Tom<20><22>Dubs<22><20>Preston-Werner', regex: '<<5c>i<5c>c*<5c>s*>', winpath: 'C:<5c>Users<5c>nodejs<5c>templates', winpath2: '<5c><5c>ServerX<5c>admin$<5c>system32<5c>'}"
        ),
        .init(
            name: "spec-1.1.0/common-18",
            source: "regex2 = '''I [dw]on't need \\d{2} apples'''\nlines  = '''\nThe first newline is\ntrimmed in literal strings.\n   All other whitespace\n   is preserved.\n'''\n",
            value:
                "{lines: 'The<20>first<20>newline<20>is<a>trimmed<20>in<20>literal<20>strings.<a><20><20><20>All<20>other<20>whitespace<a><20><20><20>is<20>preserved.<a>', regex2: 'I<20>[dw]on't<20>need<20><5c>d{2}<20>apples'}"
        ),
        .init(
            name: "spec-1.1.0/common-19",
            source:
                "quot15 = '''Here are fifteen quotation marks: \"\"\"\"\"\"\"\"\"\"\"\"\"\"\"'''\n\n# apos15 = '''Here are fifteen apostrophes: ''''''''''''''''''  # INVALID\napos15 = \"Here are fifteen apostrophes: '''''''''''''''\"\n\n# 'That,' she said, 'is still pointless.'\nstr = ''''That,' she said, 'is still pointless.''''\n",
            value:
                "{apos15: 'Here<20>are<20>fifteen<20>apostrophes:<20>'''''''''''''''', quot15: 'Here<20>are<20>fifteen<20>quotation<20>marks:<20><22><22><22><22><22><22><22><22><22><22><22><22><22><22><22>', str: ''That,'<20>she<20>said,<20>'is<20>still<20>pointless.''}"
        ),
        .init(
            name: "spec-1.1.0/common-20",
            source: "int1 = +99\nint2 = 42\nint3 = 0\nint4 = -17\n",
            value: "{int1: integer 99, int2: integer 42, int3: integer 0, int4: integer -17}"
        ),
        .init(
            name: "spec-1.1.0/common-21",
            source: "int5 = 1_000\nint6 = 5_349_221\nint7 = 53_49_221  # Indian number system grouping\nint8 = 1_2_3_4_5  # VALID but discouraged\n",
            value: "{int5: integer 1000, int6: integer 5349221, int7: integer 5349221, int8: integer 12345}"
        ),
        .init(
            name: "spec-1.1.0/common-22",
            source:
                "# hexadecimal with prefix `0x`\nhex1 = 0xDEADBEEF\nhex2 = 0xdeadbeef\nhex3 = 0xdead_beef\n\n# octal with prefix `0o`\noct1 = 0o01234567\noct2 = 0o755 # useful for Unix file permissions\n\n# binary with prefix `0b`\nbin1 = 0b11010110\n",
            value: "{bin1: integer 214, hex1: integer 3735928559, hex2: integer 3735928559, hex3: integer 3735928559, oct1: integer 342391, oct2: integer 493}"
        ),
        .init(
            name: "spec-1.1.0/common-23",
            source: "# fractional\nflt1 = +1.0\nflt2 = 3.1415\nflt3 = -0.01\n\n# exponent\nflt4 = 5e+22\nflt5 = 1e06\nflt6 = -2E-2\n\n# both\nflt7 = 6.626e-34\n",
            value: "{flt1: float 1.0, flt2: float 3.1415, flt3: float -0.01, flt4: float 5e+22, flt5: float 1000000.0, flt6: float -0.02, flt7: float 6.626e-34}"
        ),
        .init(
            name: "spec-1.1.0/common-24",
            source: "flt8 = 224_617.445_991_228\n",
            value: "{flt8: float 224617.445991228}"
        ),
        .init(
            name: "spec-1.1.0/common-25",
            source:
                "# infinity\nsf1 = inf  # positive infinity\nsf2 = +inf # positive infinity\nsf3 = -inf # negative infinity\n\n# not a number\nsf4 = nan  # actual sNaN/qNaN encoding is implementation-specific\nsf5 = +nan # same as `nan`\nsf6 = -nan # valid, actual encoding is implementation-specific\n",
            value: "{sf1: float inf, sf2: float inf, sf3: float -inf, sf4: float nan, sf5: float nan, sf6: float nan}"
        ),
        .init(
            name: "spec-1.1.0/common-26",
            source: "bool1 = true\nbool2 = false\n",
            value: "{bool1: boolean true, bool2: boolean false}"
        ),
        .init(
            name: "spec-1.1.0/common-27",
            source: "odt1 = 1979-05-27T07:32:00Z\nodt2 = 1979-05-27T00:32:00-07:00\nodt3 = 1979-05-27T00:32:00.5-07:00\nodt4 = 1979-05-27T00:32:00.999-07:00\n",
            value: "{odt1: datetime 1979-05-27T07:32:00Z, odt2: datetime 1979-05-27T00:32:00-07:00, odt3: datetime 1979-05-27T00:32:00.5-07:00, odt4: datetime 1979-05-27T00:32:00.999-07:00}"
        ),
        .init(
            name: "spec-1.1.0/common-28",
            source: "odt4 = 1979-05-27 07:32:00Z\n",
            value: "{odt4: datetime 1979-05-27T07:32:00Z}"
        ),
        .init(
            name: "spec-1.1.0/common-29",
            source: "odt5 = 1979-05-27 07:32Z\nodt6 = 1979-05-27 07:32-07:00\n",
            value: "{odt5: datetime 1979-05-27T07:32:00Z, odt6: datetime 1979-05-27T07:32:00-07:00}"
        ),
        .init(
            name: "spec-1.1.0/common-3",
            source: "key = \"value\"\nbare_key = \"value\"\nbare-key = \"value\"\n1234 = \"value\"\n",
            value: "{1234: 'value', bare-key: 'value', bare_key: 'value', key: 'value'}"
        ),
        .init(
            name: "spec-1.1.0/common-30",
            source: "ldt1 = 1979-05-27T07:32:00\nldt2 = 1979-05-27T07:32:00.5\nldt3 = 1979-05-27T00:32:00.999\n",
            value: "{ldt1: datetime-local 1979-05-27T07:32:00, ldt2: datetime-local 1979-05-27T07:32:00.5, ldt3: datetime-local 1979-05-27T00:32:00.999}"
        ),
        .init(
            name: "spec-1.1.0/common-31",
            source: "ldt3 = 1979-05-27T07:32\n",
            value: "{ldt3: datetime-local 1979-05-27T07:32:00}"
        ),
        .init(
            name: "spec-1.1.0/common-32",
            source: "ld1 = 1979-05-27\n",
            value: "{ld1: date-local 1979-05-27}"
        ),
        .init(
            name: "spec-1.1.0/common-33",
            source: "lt1 = 07:32:00\nlt2 = 00:32:00.5\nlt3 = 00:32:00.999\n",
            value: "{lt1: time-local 07:32:00, lt2: time-local 00:32:00.5, lt3: time-local 00:32:00.999}"
        ),
        .init(
            name: "spec-1.1.0/common-34",
            source: "lt3 = 07:32\n",
            value: "{lt3: time-local 07:32:00}"
        ),
        .init(
            name: "spec-1.1.0/common-35",
            source:
                "integers = [ 1, 2, 3 ]\ncolors = [ \"red\", \"yellow\", \"green\" ]\nnested_arrays_of_ints = [ [ 1, 2 ], [3, 4, 5] ]\nnested_mixed_array = [ [ 1, 2 ], [\"a\", \"b\", \"c\"] ]\nstring_array = [ \"all\", 'strings', \"\"\"are the same\"\"\", '''type''' ]\n\n# Mixed-type arrays are allowed\nnumbers = [ 0.1, 0.2, 0.5, 1, 2, 5 ]\ncontributors = [\n  \"Foo Bar <foo@example.com>\",\n  { name = \"Baz Qux\", email = \"bazqux@example.com\", url = \"https://example.com/bazqux\" }\n]\n",
            value:
                "{colors: ['red', 'yellow', 'green'], contributors: ['Foo<20>Bar<20><foo@example.com>', {email: 'bazqux@example.com', name: 'Baz<20>Qux', url: 'https://example.com/bazqux'}], integers: [integer 1, integer 2, integer 3], nested_arrays_of_ints: [[integer 1, integer 2], [integer 3, integer 4, integer 5]], nested_mixed_array: [[integer 1, integer 2], ['a', 'b', 'c']], numbers: [float 0.1, float 0.2, float 0.5, integer 1, integer 2, integer 5], string_array: ['all', 'strings', 'are<20>the<20>same', 'type']}"
        ),
        .init(
            name: "spec-1.1.0/common-36",
            source: "integers2 = [\n  1, 2, 3\n]\n\nintegers3 = [\n  1,\n  2, # this is ok\n]\n",
            value: "{integers2: [integer 1, integer 2, integer 3], integers3: [integer 1, integer 2]}"
        ),
        .init(
            name: "spec-1.1.0/common-37",
            source: "[table]\n",
            value: "{table: {}}"
        ),
        .init(
            name: "spec-1.1.0/common-38",
            source: "[table-1]\nkey1 = \"some string\"\nkey2 = 123\n\n[table-2]\nkey1 = \"another string\"\nkey2 = 456\n",
            value: "{table-1: {key1: 'some<20>string', key2: integer 123}, table-2: {key1: 'another<20>string', key2: integer 456}}"
        ),
        .init(
            name: "spec-1.1.0/common-39",
            source: "[dog.\"tater.man\"]\ntype.name = \"pug\"\n",
            value: "{dog: {tater.man: {type: {name: 'pug'}}}}"
        ),
        .init(
            name: "spec-1.1.0/common-4",
            source: "\"127.0.0.1\" = \"value\"\n\"character encoding\" = \"value\"\n\"\u{28E}\u{1DD}\u{29E}\" = \"value\"\n'key2' = \"value\"\n'quoted \"value\"' = \"value\"\n",
            value: "{127.0.0.1: 'value', character<20>encoding: 'value', key2: 'value', quoted<20><22>value<22>: 'value', <28e><1dd><29e>: 'value'}"
        ),
        .init(
            name: "spec-1.1.0/common-40",
            source:
                "[a.b.c]            # this is best practice\n[ d.e.f ]          # same as [d.e.f]\n[ g .  h  . i ]    # same as [g.h.i]\n[ j . \"\u{29E}\" . 'l' ]  # same as [j.\"\u{29E}\".'l']\n",
            value: "{a: {b: {c: {}}}, d: {e: {f: {}}}, g: {h: {i: {}}}, j: {<29e>: {l: {}}}}"
        ),
        .init(
            name: "spec-1.1.0/common-41",
            source: "# [x] you\n# [x.y] don't\n# [x.y.z] need these\n[x.y.z.w] # for this to work\n\n[x] # defining a super-table afterward is ok\n",
            value: "{x: {y: {z: {w: {}}}}}"
        ),
        .init(
            name: "spec-1.1.0/common-42",
            source: "# VALID BUT DISCOURAGED\n[fruit.apple]\n[animal]\n[fruit.orange]\n",
            value: "{animal: {}, fruit: {apple: {}, orange: {}}}"
        ),
        .init(
            name: "spec-1.1.0/common-43",
            source: "# RECOMMENDED\n[fruit.apple]\n[fruit.orange]\n[animal]\n",
            value: "{animal: {}, fruit: {apple: {}, orange: {}}}"
        ),
        .init(
            name: "spec-1.1.0/common-44",
            source: "# Top-level table begins.\nname = \"Fido\"\nbreed = \"pug\"\n\n# Top-level table ends.\n[owner]\nname = \"Regina Dogman\"\nmember_since = 1999-08-04\n",
            value: "{breed: 'pug', name: 'Fido', owner: {member_since: date-local 1999-08-04, name: 'Regina<20>Dogman'}}"
        ),
        .init(
            name: "spec-1.1.0/common-45",
            source:
                "fruit.apple.color = \"red\"\n# Defines a table named fruit\n# Defines a table named fruit.apple\n\nfruit.apple.taste.sweet = true\n# Defines a table named fruit.apple.taste\n# fruit and fruit.apple were already created\n",
            value: "{fruit: {apple: {color: 'red', taste: {sweet: boolean true}}}}"
        ),
        .init(
            name: "spec-1.1.0/common-46",
            source:
                "[fruit]\napple.color = \"red\"\napple.taste.sweet = true\n\n# [fruit.apple]  # INVALID\n# [fruit.apple.taste]  # INVALID\n\n[fruit.apple.texture]  # you can add sub-tables\nsmooth = true\n",
            value: "{fruit: {apple: {color: 'red', taste: {sweet: boolean true}, texture: {smooth: boolean true}}}}"
        ),
        .init(
            name: "spec-1.1.0/common-47",
            source:
                "name = { first = \"Tom\", last = \"Preston-Werner\" }\npoint = {x=1, y=2}\nanimal = { type.name = \"pug\" }\ncontact = {\n    personal = {\n        name = \"Donald Duck\",\n        email = \"donald@duckburg.com\",\n    },\n    work = {\n        name = \"Coin cleaner\",\n        email = \"donald@ScroogeCorp.com\",\n    },\n}\n",
            value:
                "{animal: {type: {name: 'pug'}}, contact: {personal: {email: 'donald@duckburg.com', name: 'Donald<20>Duck'}, work: {email: 'donald@ScroogeCorp.com', name: 'Coin<20>cleaner'}}, name: {first: 'Tom', last: 'Preston-Werner'}, point: {x: integer 1, y: integer 2}}"
        ),
        .init(
            name: "spec-1.1.0/common-48",
            source:
                "[name]\nfirst = \"Tom\"\nlast = \"Preston-Werner\"\n\n[point]\nx = 1\ny = 2\n\n[animal]\ntype.name = \"pug\"\n\n[contact.personal]\nname = \"Donald Duck\"\nemail = \"donald@duckburg.com\"\n\n[contact.work]\nname = \"Coin cleaner\"\nemail = \"donald@ScroogeCorp.com\"\n",
            value:
                "{animal: {type: {name: 'pug'}}, contact: {personal: {email: 'donald@duckburg.com', name: 'Donald<20>Duck'}, work: {email: 'donald@ScroogeCorp.com', name: 'Coin<20>cleaner'}}, name: {first: 'Tom', last: 'Preston-Werner'}, point: {x: integer 1, y: integer 2}}"
        ),
        .init(
            name: "spec-1.1.0/common-49",
            source: "[product]\ntype = { name = \"Nail\" }\n# type.edible = false  # INVALID\n",
            value: "{product: {type: {name: 'Nail'}}}"
        ),
        .init(
            name: "spec-1.1.0/common-50",
            source: "[product]\ntype.name = \"Nail\"\n# type = { edible = false }  # INVALID\n",
            value: "{product: {type: {name: 'Nail'}}}"
        ),
        .init(
            name: "spec-1.1.0/common-51",
            source: "[[product]]\nname = \"Hammer\"\nsku = 738594937\n\n[[product]]  # empty table within the array\n\n[[product]]\nname = \"Nail\"\nsku = 284758393\n\ncolor = \"gray\"\n",
            value: "{product: [{name: 'Hammer', sku: integer 738594937}, {}, {color: 'gray', name: 'Nail', sku: integer 284758393}]}"
        ),
        .init(
            name: "spec-1.1.0/common-52",
            source:
                "[[fruits]]\nname = \"apple\"\n\n[fruits.physical]  # subtable\ncolor = \"red\"\nshape = \"round\"\n\n[[fruits.varieties]]  # nested array of tables\nname = \"red delicious\"\n\n[[fruits.varieties]]\nname = \"granny smith\"\n\n\n[[fruits]]\nname = \"banana\"\n\n[[fruits.varieties]]\nname = \"plantain\"\n",
            value:
                "{fruits: [{name: 'apple', physical: {color: 'red', shape: 'round'}, varieties: [{name: 'red<20>delicious'}, {name: 'granny<20>smith'}]}, {name: 'banana', varieties: [{name: 'plantain'}]}]}"
        ),
        .init(
            name: "spec-1.1.0/common-53",
            source: "points = [ { x = 1, y = 2, z = 3 },\n           { x = 7, y = 8, z = 9 },\n           { x = 2, y = 4, z = 8 } ]\n",
            value: "{points: [{x: integer 1, y: integer 2, z: integer 3}, {x: integer 7, y: integer 8, z: integer 9}, {x: integer 2, y: integer 4, z: integer 8}]}"
        ),
        .init(
            name: "spec-1.1.0/common-6",
            source: "name = \"Orange\"\nphysical.color = \"orange\"\nphysical.shape = \"round\"\nsite.\"google.com\" = true\n",
            value: "{name: 'Orange', physical: {color: 'orange', shape: 'round'}, site: {google.com: boolean true}}"
        ),
        .init(
            name: "spec-1.1.0/common-7",
            source: "fruit.name = \"banana\"       # this is best practice\nfruit. color = \"yellow\"     # same as fruit.color\nfruit . flavor = \"banana\"   # same as fruit.flavor\n",
            value: "{fruit: {color: 'yellow', flavor: 'banana', name: 'banana'}}"
        ),
        .init(
            name: "spec-1.1.0/common-8",
            source: "# This makes the key \"fruit\" into a table.\nfruit.apple.smooth = true\n\n# So then you can add to the table \"fruit\" like so:\nfruit.orange = 2\n",
            value: "{fruit: {apple: {smooth: boolean true}, orange: integer 2}}"
        ),
        .init(
            name: "spec-1.1.0/common-9",
            source:
                "# VALID BUT DISCOURAGED\n\napple.type = \"fruit\"\norange.type = \"fruit\"\n\napple.skin = \"thin\"\norange.skin = \"thick\"\n\napple.color = \"red\"\norange.color = \"orange\"\n",
            value: "{apple: {color: 'red', skin: 'thin', type: 'fruit'}, orange: {color: 'orange', skin: 'thick', type: 'fruit'}}"
        ),
        .init(
            name: "spec-example-1-compact",
            source:
                "#Useless spaces eliminated.\ntitle=\"TOML Example\"\n[owner]\nname=\"Lance Uppercut\"\ndob=1979-05-27T07:32:00-08:00#First class dates\n[database]\nserver=\"192.168.1.1\"\nports=[8001,8001,8002]\nconnection_max=5000\nenabled=true\n[servers]\n[servers.alpha]\nip=\"10.0.0.1\"\ndc=\"eqdc10\"\n[servers.beta]\nip=\"10.0.0.2\"\ndc=\"eqdc10\"\n[clients]\ndata=[[\"gamma\",\"delta\"],[1,2]]\nhosts=[\n\"alpha\",\n\"omega\"\n]\n",
            value:
                "{clients: {data: [['gamma', 'delta'], [integer 1, integer 2]], hosts: ['alpha', 'omega']}, database: {connection_max: integer 5000, enabled: boolean true, ports: [integer 8001, integer 8001, integer 8002], server: '192.168.1.1'}, owner: {dob: datetime 1979-05-27T07:32:00-08:00, name: 'Lance<20>Uppercut'}, servers: {alpha: {dc: 'eqdc10', ip: '10.0.0.1'}, beta: {dc: 'eqdc10', ip: '10.0.0.2'}}, title: 'TOML<20>Example'}"
        ),
        .init(
            name: "spec-example-1",
            source:
                "# This is a TOML document. Boom.\n\ntitle = \"TOML Example\"\n\n[owner]\nname = \"Lance Uppercut\"\ndob = 1979-05-27T07:32:00-08:00 # First class dates? Why not?\n\n[database]\nserver = \"192.168.1.1\"\nports = [ 8001, 8001, 8002 ]\nconnection_max = 5000\nenabled = true\n\n[servers]\n\n  # You can indent as you please. Tabs or spaces. TOML don't care.\n  [servers.alpha]\n  ip = \"10.0.0.1\"\n  dc = \"eqdc10\"\n\n  [servers.beta]\n  ip = \"10.0.0.2\"\n  dc = \"eqdc10\"\n\n[clients]\ndata = [ [\"gamma\", \"delta\"], [1, 2] ]\n\n# Line breaks are OK when inside arrays\nhosts = [\n  \"alpha\",\n  \"omega\"\n]\n",
            value:
                "{clients: {data: [['gamma', 'delta'], [integer 1, integer 2]], hosts: ['alpha', 'omega']}, database: {connection_max: integer 5000, enabled: boolean true, ports: [integer 8001, integer 8001, integer 8002], server: '192.168.1.1'}, owner: {dob: datetime 1979-05-27T07:32:00-08:00, name: 'Lance<20>Uppercut'}, servers: {alpha: {dc: 'eqdc10', ip: '10.0.0.1'}, beta: {dc: 'eqdc10', ip: '10.0.0.2'}}, title: 'TOML<20>Example'}"
        ),
        .init(
            name: "string/basic-escape-01",
            source: "# Escape \"\ntest = \"\\\"one\\\"\"\n",
            value: "{test: '<22>one<22>'}"
        ),
        .init(
            name: "string/basic-escape-02",
            source: "# Escape \\ and then \"\ntest = \"\\\\\\\"one\"\n",
            value: "{test: '<5c><22>one'}"
        ),
        .init(
            name: "string/basic-escape-03",
            source: "# Escape \\ four times and then \"\ntest = \"\\\\\\\\\\\\\\\\\\\"one\"\n",
            value: "{test: '<5c><5c><5c><5c><22>one'}"
        ),
        .init(
            name: "string/empty",
            source: "answer = \"\"\n",
            value: "{answer: ''}"
        ),
        .init(
            name: "string/ends-in-whitespace-escape",
            source: "beee = \"\"\"\nheeee\ngeeee\\  \n\n\n      \"\"\"\n",
            value: "{beee: 'heeee<a>geeee'}"
        ),
        .init(
            name: "string/escape-esc",
            source: "esc = \"\\e There is no escape! \\e\"\n",
            value: "{esc: '<1b><20>There<20>is<20>no<20>escape!<20><1b>'}"
        ),
        .init(
            name: "string/escape-tricky",
            source:
                "end_esc = \"String does not end here\\\" but ends here\\\\\"\nlit_end_esc = 'String ends here\\'\n\nmultiline_unicode = \"\"\"\n\\u00a0\"\"\"\n\nmultiline_not_unicode = \"\"\"\n\\\\u0041\"\"\"\n\nmultiline_end_esc = \"\"\"When will it end? \\\"\"\"...\"\"\\\" should be here\\\"\"\"\"\n\nlit_multiline_not_unicode = '''\n\\u007f'''\n\nlit_multiline_end = '''There is no escape\\'''\n",
            value:
                "{end_esc: 'String<20>does<20>not<20>end<20>here<22><20>but<20>ends<20>here<5c>', lit_end_esc: 'String<20>ends<20>here<5c>', lit_multiline_end: 'There<20>is<20>no<20>escape<5c>', lit_multiline_not_unicode: '<5c>u007f', multiline_end_esc: 'When<20>will<20>it<20>end?<20><22><22><22>...<22><22><22><20>should<20>be<20>here<22>', multiline_not_unicode: '<5c>u0041', multiline_unicode: '<a0>'}"
        ),
        .init(
            name: "string/escaped-escape",
            source: "answer = \"\\\\x64\"\n",
            value: "{answer: '<5c>x64'}"
        ),
        .init(
            name: "string/escapes",
            source:
                "backspace     = \"|\\b.\"\ntab           = \"|\\t.\"\nnewline       = \"|\\n.\"\nformfeed      = \"|\\f.\"\ncarriage      = \"|\\r.\"\nquote         = \"|\\\".\"\nbackslash     = \"|\\\\.\"\ndelete        = \"|\\u007F.\"\nunitseparator = \"|\\u001F.\"\n\n# \\u is escaped, so should NOT be interperted as a \\u escape.\nnotunicode1   = \"|\\\\u.\"\nnotunicode2   = \"|\\u005Cu.\"\nnotunicode3   = \"|\\\\u0075.\"\nnotunicode4   = \"|\\\\\\u0075.\"\n",
            value:
                "{backslash: '|<5c>.', backspace: '|<8>.', carriage: '|<d>.', delete: '|<7f>.', formfeed: '|<c>.', newline: '|<a>.', notunicode1: '|<5c>u.', notunicode2: '|<5c>u.', notunicode3: '|<5c>u0075.', notunicode4: '|<5c>u.', quote: '|<22>.', tab: '|<9>.', unitseparator: '|<1f>.'}"
        ),
        .init(
            name: "string/hex-escape",
            source:
                "# \\x for the first 255 codepoints\n\nwhitespace      = \"\\x20 \\x09 \\x1b \\x0d\\x0a\"\nbs              = \"\\x7f\"\nnul             = \"\\x00\"\nhello           = \"\\x68\\x65\\x6c\\x6c\\x6f\\x0a\"\nhigher-than-127 = \"S\\xf8rmirb\\xe6ren\"\n\nmultiline = \"\"\"\n\\x20 \\x09 \\x1b \\x0d\\x0a\n\\x7f\n\\x00\n\\x68\\x65\\x6c\\x6c\\x6f\\x0a\n\\x53\\xF8\\x72\\x6D\\x69\\x72\\x62\\xE6\\x72\\x65\\x6E\n\"\"\"\n\n# Not inside literals.\nliteral = '\\x20 \\x09 \\x0d\\x0a'\nmultiline-literal = '''\n\\x20 \\x09 \\x0d\\x0a\n'''\n",
            value:
                "{bs: '<7f>', hello: 'hello<a>', higher-than-127: 'S<f8>rmirb<e6>ren', literal: '<5c>x20<20><5c>x09<20><5c>x0d<5c>x0a', multiline: '<20><20><9><20><1b><20><d><a><a><7f><a><0><a>hello<a><a>S<f8>rmirb<e6>ren<a>', multiline-literal: '<5c>x20<20><5c>x09<20><5c>x0d<5c>x0a<a>', nul: '<0>', whitespace: '<20><20><9><20><1b><20><d><a>'}"
        ),
        .init(
            name: "string/multibyte-escape",
            source:
                "# Test each multibyte length: 2, 3, and 4 bytes:\n# \u{251} \u{20AC} \u{10AF1}\n\nbasic-1    = \"\\u0251 \\u20ac \\U00010AF1 \\u0251\\u20ac\\U00010AF1\"\nml-basic-1 = \"\"\"\\u0251 \\u20ac \\U00010AF1 \\u0251\\u20ac\\U00010AF1\"\"\"\n\n# Again, but only using \\U\nbasic-2    = \"\\U00000251 \\U000020ac \\U00010AF1 \\U00000251\\U000020ac\\U00010AF1\"\nml-basic-2 = \"\"\"\\U00000251 \\U000020ac \\U00010AF1 \\U00000251\\U000020ac\\U00010AF1\"\"\"\n",
            value:
                "{basic-1: '<251><20><20ac><20><10af1><20><251><20ac><10af1>', basic-2: '<251><20><20ac><20><10af1><20><251><20ac><10af1>', ml-basic-1: '<251><20><20ac><20><10af1><20><251><20ac><10af1>', ml-basic-2: '<251><20><20ac><20><10af1><20><251><20ac><10af1>'}"
        ),
        .init(
            name: "string/multibyte",
            source:
                "# Test each multibyte length: 2, 3, and 4 bytes:\n# \u{251} \u{20AC} \u{10AF1}\n\nbasic    = \"\u{251} \u{20AC} \u{10AF1} \u{251}\u{20AC}\u{10AF1}\"\nraw      = '\u{251} \u{20AC} \u{10AF1} \u{251}\u{20AC}\u{10AF1}'\nml-basic = \"\"\"\u{251} \u{20AC} \u{10AF1} \u{251}\u{20AC}\u{10AF1}\"\"\"\nml-raw   = '''\u{251} \u{20AC} \u{10AF1} \u{251}\u{20AC}\u{10AF1}'''\n",
            value:
                "{basic: '<251><20><20ac><20><10af1><20><251><20ac><10af1>', ml-basic: '<251><20><20ac><20><10af1><20><251><20ac><10af1>', ml-raw: '<251><20><20ac><20><10af1><20><251><20ac><10af1>', raw: '<251><20><20ac><20><10af1><20><251><20ac><10af1>'}"
        ),
        .init(
            name: "string/multiline-empty",
            source:
                "empty-1 = \"\"\"\"\"\"\n\n# A newline immediately following the opening delimiter will be trimmed.\nempty-2 = \"\"\"\n\"\"\"\n\n# \\ at the end of line trims newlines as well; note that last \\ is followed by\n# two spaces, which are ignored.\nempty-3 = \"\"\"\\\n    \"\"\"\nempty-4 = \"\"\"\\\n   \\\n   \\  \n   \"\"\"\n\n",
            value: "{empty-1: '', empty-2: '', empty-3: '', empty-4: ''}"
        ),
        .init(
            name: "string/multiline-escaped-crlf",
            source: "# The following line should be an unescaped backslash followed by a Windows\r\n# newline sequence (\"\\r\\n\")\r\n0=\"\"\"\\\r\n\"\"\"\r\n",
            value: "{0: ''}"
        ),
        .init(
            name: "string/multiline-quotes",
            source:
                "# Make sure that quotes inside multiline strings are allowed, including right\n# after the opening '''/\"\"\" and before the closing '''/\"\"\"\n\nlit_one = ''''one quote''''\nlit_two = '''''two quotes'''''\nlit_one_space = ''' 'one quote' '''\nlit_two_space = ''' ''two quotes'' '''\n\none = \"\"\"\"one quote\"\"\"\"\ntwo = \"\"\"\"\"two quotes\"\"\"\"\"\none_space = \"\"\" \"one quote\" \"\"\"\ntwo_space = \"\"\" \"\"two quotes\"\" \"\"\"\n\nmismatch1 = \"\"\"aaa'''bbb\"\"\"\nmismatch2 = '''aaa\"\"\"bbb'''\n\n# Three opening \"\"\", then one escaped \", then two \"\" (allowed), and then three\n# closing \"\"\"\nescaped = \"\"\"lol\\\"\"\"\"\"\"\n\nfive-quotes = \"\"\"\nClosing with five quotes\n\"\"\"\"\"\nfour-quotes = \"\"\"\nClosing with four quotes\n\"\"\"\"\n",
            value:
                "{escaped: 'lol<22><22><22>', five-quotes: 'Closing<20>with<20>five<20>quotes<a><22><22>', four-quotes: 'Closing<20>with<20>four<20>quotes<a><22>', lit_one: ''one<20>quote'', lit_one_space: '<20>'one<20>quote'<20>', lit_two: '''two<20>quotes''', lit_two_space: '<20>''two<20>quotes''<20>', mismatch1: 'aaa'''bbb', mismatch2: 'aaa<22><22><22>bbb', one: '<22>one<20>quote<22>', one_space: '<20><22>one<20>quote<22><20>', two: '<22><22>two<20>quotes<22><22>', two_space: '<20><22><22>two<20>quotes<22><22><20>'}"
        ),
        .init(
            name: "string/multiline",
            source:
                "# NOTE: this file includes some literal tab characters.\n\nequivalent_one = \"The quick brown fox jumps over the lazy dog.\"\nequivalent_two = \"\"\"\nThe quick brown \\\n\n\n  fox jumps over \\\n    the lazy dog.\"\"\"\n\nequivalent_three = \"\"\"\\\n       The quick brown \\\n       fox jumps over \\\n       the lazy dog.\\\n       \"\"\"\n\nwhitespace-after-bs = \"\"\"\\\n       The quick brown \\\n       fox jumps over \\   \n       the lazy dog.\\\t\n       \"\"\"\n\nno-space = \"\"\"a\\\n    b\"\"\"\n\n# Has tab character.\nkeep-ws-before = \"\"\"a   \t\\\n   b\"\"\"\n\nescape-bs-1 = \"\"\"a \\\\\nb\"\"\"\n\nescape-bs-2 = \"\"\"a \\\\\\\nb\"\"\"\n\nescape-bs-3 = \"\"\"a \\\\\\\\\n  b\"\"\"\n",
            value:
                "{equivalent_one: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.', equivalent_three: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.', equivalent_two: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.', escape-bs-1: 'a<20><5c><a>b', escape-bs-2: 'a<20><5c>b', escape-bs-3: 'a<20><5c><5c><a><20><20>b', keep-ws-before: 'a<20><20><20><9>b', no-space: 'ab', whitespace-after-bs: 'The<20>quick<20>brown<20>fox<20>jumps<20>over<20>the<20>lazy<20>dog.'}"
        ),
        .init(
            name: "string/nl",
            source: "nl_mid = \"val\\nue\"\nnl_end = \"\"\"value\\n\"\"\"\n\nlit_nl_end = '''value\\n'''\nlit_nl_mid = 'val\\nue'\nlit_nl_uni = 'val\\ue'\n",
            value: "{lit_nl_end: 'value<5c>n', lit_nl_mid: 'val<5c>nue', lit_nl_uni: 'val<5c>ue', nl_end: 'value<a>', nl_mid: 'val<a>ue'}"
        ),
        .init(
            name: "string/quoted-unicode",
            source:
                "\nescaped_string = \"\\u0000 \\u0008 \\u000c \\U00000041 \\u007f \\u0080 \\u00ff \\ud7ff \\ue000 \\uffff \\U00010000 \\U0010ffff\"\nnot_escaped_string = '\\u0000 \\u0008 \\u000c \\U00000041 \\u007f \\u0080 \\u00ff \\ud7ff \\ue000 \\uffff \\U00010000 \\U0010ffff'\n\nbasic_string = \"~ \u{80} \u{FF} \u{D7FF} \u{E000} \u{FFFF} \u{10000} \u{10FFFF}\"\nliteral_string = '~ \u{80} \u{FF} \u{D7FF} \u{E000} \u{FFFF} \u{10000} \u{10FFFF}'\n",
            value:
                "{basic_string: '~<20><80><20><ff><20><d7ff><20><e000><20><ffff><20><10000><20><10ffff>', escaped_string: '<0><20><8><20><c><20>A<20><7f><20><80><20><ff><20><d7ff><20><e000><20><ffff><20><10000><20><10ffff>', literal_string: '~<20><80><20><ff><20><d7ff><20><e000><20><ffff><20><10000><20><10ffff>', not_escaped_string: '<5c>u0000<20><5c>u0008<20><5c>u000c<20><5c>U00000041<20><5c>u007f<20><5c>u0080<20><5c>u00ff<20><5c>ud7ff<20><5c>ue000<20><5c>uffff<20><5c>U00010000<20><5c>U0010ffff'}"
        ),
        .init(
            name: "string/raw-empty",
            source: "empty = ''\n",
            value: "{empty: ''}"
        ),
        .init(
            name: "string/raw-multiline",
            source:
                "# Single ' should be allowed.\noneline = '''This string has a ' quote character.'''\n\n# A newline immediately following the opening delimiter will be trimmed.\nfirstnl = '''\nThis string has a ' quote character.'''\n\n# All other whitespace and newline characters remain intact.\nmultiline = '''\nThis string\nhas ' a quote character\nand more than\none newline\nin it.'''\n\n# Tab character in literal string does not need to be escaped\nmultiline_with_tab = '''First line\n\t Followed by a tab'''\n\nthis-str-has-apostrophes='''' there's one already\n'' two more\n'''''\n",
            value:
                "{firstnl: 'This<20>string<20>has<20>a<20>'<20>quote<20>character.', multiline: 'This<20>string<a>has<20>'<20>a<20>quote<20>character<a>and<20>more<20>than<a>one<20>newline<a>in<20>it.', multiline_with_tab: 'First<20>line<a><9><20>Followed<20>by<20>a<20>tab', oneline: 'This<20>string<20>has<20>a<20>'<20>quote<20>character.', this-str-has-apostrophes: ''<20>there's<20>one<20>already<a>''<20>two<20>more<a>'''}"
        ),
        .init(
            name: "string/raw",
            source:
                "backspace = 'This string has a \\b backspace character.'\ntab = 'This string has a \\t tab character.'\nunescaped_tab = 'This string has an \t unescaped tab character.'\nnewline = 'This string has a \\n new line character.'\nformfeed = 'This string has a \\f form feed character.'\ncarriage = 'This string has a \\r carriage return character.'\nslash = 'This string has a \\/ slash character.'\nbackslash = 'This string has a \\\\ backslash character.'\n",
            value:
                "{backslash: 'This<20>string<20>has<20>a<20><5c><5c><20>backslash<20>character.', backspace: 'This<20>string<20>has<20>a<20><5c>b<20>backspace<20>character.', carriage: 'This<20>string<20>has<20>a<20><5c>r<20>carriage<20>return<20>character.', formfeed: 'This<20>string<20>has<20>a<20><5c>f<20>form<20>feed<20>character.', newline: 'This<20>string<20>has<20>a<20><5c>n<20>new<20>line<20>character.', slash: 'This<20>string<20>has<20>a<20><5c>/<20>slash<20>character.', tab: 'This<20>string<20>has<20>a<20><5c>t<20>tab<20>character.', unescaped_tab: 'This<20>string<20>has<20>an<20><9><20>unescaped<20>tab<20>character.'}"
        ),
        .init(
            name: "string/simple",
            source: "answer = \"You are not drinking enough whisky.\"\n",
            value: "{answer: 'You<20>are<20>not<20>drinking<20>enough<20>whisky.'}"
        ),
        .init(
            name: "string/start-mb",
            source:
                "# Start first line with a multibyte character.\n#\n# https://github.com/marzer/tomlplusplus/issues/190\ns1 = \"\u{A7}\"\ns2 = '\u{A7}'\ns3 = \"\"\"\\\n\u{A7}\"\"\"\ns4 = \"\"\"\n\u{A7}\"\"\"\ns5 = \"\"\"\u{A7}\"\"\"\ns6 = '''\n\u{A7}'''\ns7 = '''\u{A7}'''\n",
            value: "{s1: '<a7>', s2: '<a7>', s3: '<a7>', s4: '<a7>', s5: '<a7>', s6: '<a7>', s7: '<a7>'}"
        ),
        .init(
            name: "string/unicode-escape",
            source:
                "delta-1 = \"\\u03B4\"\ndelta-2 = \"\\U000003B4\"\na       = \"\\u0061\"\nb       = \"\\u0062\"\nc       = \"\\U00000063\"\nnull-1  = \"\\u0000\"\nnull-2  = \"\\U00000000\"\n\nml-delta-1 = \"\"\"\\u03B4\"\"\"\nml-delta-2 = \"\"\"\\U000003B4\"\"\"\nml-a       = \"\"\"\\u0061\"\"\"\nml-b       = \"\"\"\\u0062\"\"\"\nml-c       = \"\"\"\\U00000063\"\"\"\nml-null-1  = \"\"\"\\u0000\"\"\"\nml-null-2  = \"\"\"\\U00000000\"\"\"\n",
            value:
                "{a: 'a', b: 'b', c: 'c', delta-1: '<3b4>', delta-2: '<3b4>', ml-a: 'a', ml-b: 'b', ml-c: 'c', ml-delta-1: '<3b4>', ml-delta-2: '<3b4>', ml-null-1: '<0>', ml-null-2: '<0>', null-1: '<0>', null-2: '<0>'}"
        ),
        .init(
            name: "string/with-pound",
            source: "pound = \"We see no # comments here.\"\npoundcomment = \"But there are # some comments here.\" # Did I # mess you up?\n",
            value: "{pound: 'We<20>see<20>no<20>#<20>comments<20>here.', poundcomment: 'But<20>there<20>are<20>#<20>some<20>comments<20>here.'}"
        ),
        .init(
            name: "table/array-empty-name",
            source: "# Silly thing to do, but valid.\n\n[['']]\na = 1\n[['']]\na = 2\n",
            value: "{: [{a: integer 1}, {a: integer 2}]}"
        ),
        .init(
            name: "table/array-empty",
            source: "[[a]]\n",
            value: "{a: [{}]}"
        ),
        .init(
            name: "table/array-implicit-and-explicit-after",
            source: "[[a.b]]\nx = 1\n\n[a]\ny = 2\n",
            value: "{a: {b: [{x: integer 1}], y: integer 2}}"
        ),
        .init(
            name: "table/array-implicit",
            source: "[[albums.songs]]\nname = \"Glory Days\"\n",
            value: "{albums: {songs: [{name: 'Glory<20>Days'}]}}"
        ),
        .init(
            name: "table/array-many",
            source:
                "[[people]]\nfirst_name = \"Bruce\"\nlast_name = \"Springsteen\"\n\n[[people]]\nfirst_name = \"Eric\"\nlast_name = \"Clapton\"\n\n[[people]]\nfirst_name = \"Bob\"\nlast_name = \"Seger\"\n",
            value: "{people: [{first_name: 'Bruce', last_name: 'Springsteen'}, {first_name: 'Eric', last_name: 'Clapton'}, {first_name: 'Bob', last_name: 'Seger'}]}"
        ),
        .init(
            name: "table/array-nest",
            source:
                "[[albums]]\nname = \"Born to Run\"\n\n  [[albums.songs]]\n  name = \"Jungleland\"\n\n  [[albums.songs]]\n  name = \"Meeting Across the River\"\n\n[[albums]]\nname = \"Born in the USA\"\n  \n  [[albums.songs]]\n  name = \"Glory Days\"\n\n  [[albums.songs]]\n  name = \"Dancing in the Dark\"\n",
            value:
                "{albums: [{name: 'Born<20>to<20>Run', songs: [{name: 'Jungleland'}, {name: 'Meeting<20>Across<20>the<20>River'}]}, {name: 'Born<20>in<20>the<20>USA', songs: [{name: 'Glory<20>Days'}, {name: 'Dancing<20>in<20>the<20>Dark'}]}]}"
        ),
        .init(
            name: "table/array-one",
            source: "[[people]]\nfirst_name = \"Bruce\"\nlast_name = \"Springsteen\"\n",
            value: "{people: [{first_name: 'Bruce', last_name: 'Springsteen'}]}"
        ),
        .init(
            name: "table/array-table-array",
            source: "[[a]]\n    [[a.b]]\n        [a.b.c]\n            d = \"val0\"\n    [[a.b]]\n        [a.b.c]\n            d = \"val1\"\n",
            value: "{a: [{b: [{c: {d: 'val0'}}, {c: {d: 'val1'}}]}]}"
        ),
        .init(
            name: "table/array-within-dotted",
            source: "[fruit]\napple.color = \"red\"\n\n[[fruit.apple.seeds]]\nsize = 2\n",
            value: "{fruit: {apple: {color: 'red', seeds: [{size: integer 2}]}}}"
        ),
        .init(
            name: "table/empty-name",
            source: "['']\nx = 1\n\n[\"\".a]\nx = 2\n\n[a.'']\nx = 3\n",
            value: "{: {a: {x: integer 2}, x: integer 1}, a: {: {x: integer 3}}}"
        ),
        .init(
            name: "table/empty",
            source: "[a]\n",
            value: "{a: {}}"
        ),
        .init(
            name: "table/keyword-with-values",
            source: "[true]\nk = 1\n\n[false]\nk = 2\n\n[inf]\nk = 3\n\n[nan]\nk = 4\n",
            value: "{false: {k: integer 2}, inf: {k: integer 3}, nan: {k: integer 4}, true: {k: integer 1}}"
        ),
        .init(
            name: "table/keyword",
            source: "[true]\n\n[false]\n\n[inf]\n\n[nan]\n\n\n",
            value: "{false: {}, inf: {}, nan: {}, true: {}}"
        ),
        .init(
            name: "table/names-with-values",
            source:
                "[a.b.c]\nkey = 1\n\n[a.\"b.c\"]\nkey = 2\n\n[a.'d.e']\nkey = 3\n\n[a.' x ']\nkey = 4\n\n[ d.e.f ]\nkey = 5\n\n[ g . h . i ]\nkey = 6\n\n[ j . \"\u{29E}\" . 'l' ]\nkey = 7\n\n[x.1.2]\nkey = 8\n",
            value:
                "{a: {<20>x<20>: {key: integer 4}, b: {c: {key: integer 1}}, b.c: {key: integer 2}, d.e: {key: integer 3}}, d: {e: {f: {key: integer 5}}}, g: {h: {i: {key: integer 6}}}, j: {<29e>: {l: {key: integer 7}}}, x: {1: {2: {key: integer 8}}}}"
        ),
        .init(
            name: "table/names",
            source: "[a.b.c]\n[a.\"b.c\"]\n[a.'d.e']\n[a.' x ']\n[ d.e.f ]\n[ g . h . i ]\n[ j . \"\u{29E}\" . 'l' ]\n\n[x.1.2]\n",
            value: "{a: {<20>x<20>: {}, b: {c: {}}, b.c: {}, d.e: {}}, d: {e: {f: {}}}, g: {h: {i: {}}}, j: {<29e>: {l: {}}}, x: {1: {2: {}}}}"
        ),
        .init(
            name: "table/no-eol-01",
            source: "# No newline at end of file.\n[table]",
            value: "{table: {}}"
        ),
        .init(
            name: "table/no-eol-02",
            source: "# No newline at end of file.\n[table]\na=1",
            value: "{table: {a: integer 1}}"
        ),
        .init(
            name: "table/sub-empty",
            source: "[a]\n[a.b]\n",
            value: "{a: {b: {}}}"
        ),
        .init(
            name: "table/sub",
            source: "[a]\nkey = 1\n\n# a.extend is a key inside the \"a\" table.\n[a.extend]\nkey = 2\n\n[a.extend.more]\nkey = 3\n",
            value: "{a: {extend: {key: integer 2, more: {key: integer 3}}, key: integer 1}}"
        ),
        .init(
            name: "table/whitespace",
            source: "[\"valid key\"]\n",
            value: "{valid<20>key: {}}"
        ),
        .init(
            name: "table/with-literal-string",
            source: "['a']\n[a.'\"b\"']\n[a.'\"b\"'.c]\nanswer = 42 \n",
            value: "{a: {<22>b<22>: {c: {answer: integer 42}}}}"
        ),
        .init(
            name: "table/with-pound",
            source: "[\"key#group\"]\nanswer = 42\n",
            value: "{key#group: {answer: integer 42}}"
        ),
        .init(
            name: "table/with-single-quotes",
            source: "['a']\n[a.'b']\n[a.'b'.c]\nanswer = 42 \n",
            value: "{a: {b: {c: {answer: integer 42}}}}"
        ),
        .init(
            name: "table/without-super-with-values",
            source: "# [x] you\n# [x.y] don't\n# [x.y.z] need these\n[x.y.z.w] # for this to work\na = 1\nb = 2\n[x] # defining a super-table afterwards is ok\nc = 3\nd = 4\n",
            value: "{x: {c: integer 3, d: integer 4, y: {z: {w: {a: integer 1, b: integer 2}}}}}"
        ),
        .init(
            name: "table/without-super",
            source: "# [x] you\n# [x.y] don't\n# [x.y.z] need these\n[x.y.z.w] # for this to work\n[x] # defining a super-table afterwards is ok\n",
            value: "{x: {y: {z: {w: {}}}}}"
        ),
    ]
}
