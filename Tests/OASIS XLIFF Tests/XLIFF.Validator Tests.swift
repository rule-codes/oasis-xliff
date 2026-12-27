import OASIS_XLIFF
import Testing

extension `XLIFF.Document Tests` {

    static func validate(
        parts: [OASIS.XLIFF.Unit.Part],
        target: Bool = true
    ) throws {
        try OASIS.XLIFF.Document(
            sourceLanguage: IETF.BCP.`47`.Tag("en"),
            targetLanguage: target ? IETF.BCP.`47`.Tag("nl") : nil,
            files: [OASIS.XLIFF.File(id: "f", nodes: [.unit(OASIS.XLIFF.Unit(id: "u", parts: parts))])]
        ).validate()
    }

    static func validate(
        source: [OASIS.XLIFF.Inline],
        target: [OASIS.XLIFF.Inline]? = nil
    ) throws {
        try validate(parts: [
            .segment(
                OASIS.XLIFF.Segment(
                    source: OASIS.XLIFF.Source(content: source),
                    target: target.map { OASIS.XLIFF.Target(content: $0) }
                )
            )
        ])
    }

    static func placeholder(
        _ id: OASIS.XLIFF.Identifier,
        _ reorder: OASIS.XLIFF.Code.Reorder? = nil
    ) -> OASIS.XLIFF.Inline {
        .standalone(
            OASIS.XLIFF.Code.Standalone(
                id: id,
                canCopy: reorder == nil ? nil : false,
                canDelete: reorder == nil ? nil : false,
                canReorder: reorder
            )
        )
    }
}

@Suite struct `XLIFF.Validator Tests` {

    @Test(arguments: [2, 3, 4])
    func `a code of the source stands once in the target, however often it is repeated`(count: Int) throws {
        let code = `XLIFF.Document Tests`.placeholder("1")
        #expect(throws: Never.self) { try `XLIFF.Document Tests`.validate(source: [code], target: [code]) }
        #expect(throws: OASIS.XLIFF.Error.duplicateIdentifier("1", element: "ph")) {
            try `XLIFF.Document Tests`.validate(source: [code], target: Array(repeating: code, count: count))
        }
    }

    @Test
    func `a code of the source stands in the target of the same part under the same element`() throws {
        let code = `XLIFF.Document Tests`.placeholder("1")
        #expect(throws: OASIS.XLIFF.Error.duplicateIdentifier("1", element: "pc")) {
            try `XLIFF.Document Tests`.validate(
                source: [code],
                target: [.spanning(OASIS.XLIFF.Code.Spanning(id: "1"))]
            )
        }
        #expect(throws: OASIS.XLIFF.Error.duplicateIdentifier("1", element: "ph")) {
            try `XLIFF.Document Tests`.validate(parts: [
                .segment(OASIS.XLIFF.Segment(source: OASIS.XLIFF.Source(content: [code]), target: OASIS.XLIFF.Target("a"))),
                .segment(OASIS.XLIFF.Segment(source: OASIS.XLIFF.Source("b"), target: OASIS.XLIFF.Target(content: [code]))),
            ])
        }
    }

    @Test(arguments: [0, 3, .max] as [UInt])
    func `an order outside the parts of its unit is refused, and such a unit has no target text`(order: UInt) {
        let parts: [OASIS.XLIFF.Unit.Part] = [
            .segment(OASIS.XLIFF.Segment(source: OASIS.XLIFF.Source("a"), target: OASIS.XLIFF.Target(order: order))),
            .segment(OASIS.XLIFF.Segment(source: OASIS.XLIFF.Source("b"), target: OASIS.XLIFF.Target("B"))),
        ]
        #expect(throws: OASIS.XLIFF.Error.invalidOrder(order, unit: "u")) { try `XLIFF.Document Tests`.validate(parts: parts) }
        #expect(OASIS.XLIFF.Unit(id: "u", parts: parts).targetText == nil)
    }

    @Test
    func `codes that may not be reordered stay together and in order, wherever they stand in the target`() throws {
        let first = `XLIFF.Document Tests`.placeholder("1", .firstNo)
        let second = `XLIFF.Document Tests`.placeholder("2", .no)
        let free = `XLIFF.Document Tests`.placeholder("3")
        for target in [[first, second, free], [free, first, second], [first, .text("x"), second, free]] {
            #expect(throws: Never.self) {
                try `XLIFF.Document Tests`.validate(source: [first, second, free], target: target)
            }
        }
        #expect(throws: OASIS.XLIFF.Error.nonReorderableSequence("2")) {
            try `XLIFF.Document Tests`.validate(source: [first, second, free], target: [first, free, second])
        }
        #expect(throws: OASIS.XLIFF.Error.nonReorderableSequence("1")) {
            try `XLIFF.Document Tests`.validate(source: [first, second], target: [first])
        }
    }

    @Test
    func `a module element that may stand once is refused a second time, and one that may be repeated is not`() throws {
        func text(_ elements: String) -> String {
            `XLIFF.Document Tests`.document(
                """
                <unit id="u" xmlns:mda="urn:oasis:names:tc:xliff:metadata:2.0" xmlns:its="http://www.w3.org/2005/11/its">\
                \(elements)<segment><source>A</source></segment></unit>
                """,
                target: false
            )
        }
        #expect(throws: Never.self) { try `XLIFF.Document Tests`.parse(text("<mda:metadata/>")) }
        #expect(throws: OASIS.XLIFF.Error.unexpectedElement("mda:metadata", in: "unit")) {
            try `XLIFF.Document Tests`.parse(text("<mda:metadata/><mda:metadata/>"))
        }
        #expect(throws: Never.self) {
            try `XLIFF.Document Tests`.parse(text("<its:provenanceRecords/><its:provenanceRecords/>"))
        }
    }

    @Test
    func `the two runs of a source are each kept, and the first one broken is named`() throws {
        let codes: [OASIS.XLIFF.Inline] = [
            `XLIFF.Document Tests`.placeholder("1", .firstNo), `XLIFF.Document Tests`.placeholder("2", .no),
            `XLIFF.Document Tests`.placeholder("3", .firstNo), `XLIFF.Document Tests`.placeholder("4", .no),
        ]
        #expect(throws: Never.self) {
            try `XLIFF.Document Tests`.validate(source: codes, target: [codes[2], codes[3], codes[0], codes[1]])
        }
        #expect(throws: OASIS.XLIFF.Error.nonReorderableSequence("1")) {
            try `XLIFF.Document Tests`.validate(source: codes, target: [codes[0], codes[2], codes[1], codes[3]])
        }
    }

    @Test
    func `a run that a free code ends in the source is kept in the target`() {
        let codes: [OASIS.XLIFF.Inline] = [
            `XLIFF.Document Tests`.placeholder("1", .firstNo), `XLIFF.Document Tests`.placeholder("2", .no),
            `XLIFF.Document Tests`.placeholder("3"), `XLIFF.Document Tests`.placeholder("4", .firstNo),
        ]
        #expect(throws: OASIS.XLIFF.Error.nonReorderableSequence("1")) {
            try `XLIFF.Document Tests`.validate(source: codes, target: [codes[0], codes[3], codes[1]])
        }
    }

    @Test
    func `the start and the end of a pair count as codes that may not be reordered`() throws {
        let start = OASIS.XLIFF.Inline.start(
            OASIS.XLIFF.Code.Start(id: "1", canCopy: false, canDelete: false, canReorder: .firstNo)
        )
        let end = OASIS.XLIFF.Inline.end(
            OASIS.XLIFF.Code.End(startReference: "1", canCopy: false, canDelete: false, canReorder: .no)
        )
        let free = `XLIFF.Document Tests`.placeholder("2")
        #expect(throws: Never.self) {
            try `XLIFF.Document Tests`.validate(source: [start, end, free], target: [free, start, end])
        }
        #expect(throws: OASIS.XLIFF.Error.nonReorderableSequence("1")) {
            try `XLIFF.Document Tests`.validate(source: [start, end, free], target: [start, free, end])
        }
    }

    @Test
    func `a target is held to the same constraints as a source`() {
        #expect(throws: OASIS.XLIFF.Error.unmatchedStart("1", element: "sc")) {
            try `XLIFF.Document Tests`.validate(source: [], target: [.start(OASIS.XLIFF.Code.Start(id: "1"))])
        }
        #expect(throws: OASIS.XLIFF.Error.subTypeWithoutType("1")) {
            try `XLIFF.Document Tests`.validate(
                source: [],
                target: [.standalone(OASIS.XLIFF.Code.Standalone(id: "1", subType: "my:b"))]
            )
        }
    }

    @Test
    func `every structural element checks its identifier, name, type and extension attributes`() {
        let bare = OASIS.XLIFF.Extensions(attributes: [W3C.XML.Attribute(name: W3C.XML.Name(local: "a"), value: "")])
        let bad = OASIS.XLIFF.Extensions(
            attributes: [W3C.XML.Attribute(name: W3C.XML.Name(local: "id", prefix: "xml"), value: "\u{1}")]
        )
        func refuses(_ error: OASIS.XLIFF.Error, _ change: (inout OASIS.XLIFF.Document) -> Void) {
            #expect(throws: error) { try `XLIFF.Document Tests`.validate(change) }
        }
        func refuses(group error: OASIS.XLIFF.Error, _ change: (inout OASIS.XLIFF.Group) -> Void) {
            var group = OASIS.XLIFF.Group(id: "g", nodes: [.unit(OASIS.XLIFF.Unit(id: "u", source: "A"))])
            change(&group)
            refuses(error) { $0.files[0].nodes = [.group(group)] }
        }
        refuses(.unexpectedAttribute("a", on: "xliff")) { $0.extensions = bare }
        refuses(.invalidCharacter(in: "file")) { $0.files[0].extensions = bad }
        refuses(.invalidValue("a b", attribute: "id", on: "file")) { $0.files[0].id = "a b" }
        refuses(.unexpectedAttribute("a", on: "note")) { $0.files[0].notes = [OASIS.XLIFF.Note("n", extensions: bare)] }
        refuses(.unexpectedAttribute("a", on: "unit")) {
            var unit = OASIS.XLIFF.Unit(id: "u", source: "A")
            unit.extensions = bare
            $0.files[0].nodes = [.unit(unit)]
        }
        refuses(group: .invalidValue("a b", attribute: "id", on: "group")) { $0.id = "a b" }
        refuses(group: .invalidCharacter(in: "group")) { $0.name = "\u{1}" }
        refuses(group: .invalidValue("menu", attribute: "type", on: "group")) { $0.type = "menu" }
        refuses(group: .unexpectedAttribute("a", on: "group")) { $0.extensions = bare }
    }
}
