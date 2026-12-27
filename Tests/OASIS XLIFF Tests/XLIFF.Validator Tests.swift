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
}
