import OASIS_XLIFF
import Testing

extension `XLIFF.Document Tests` {

    static let core = "urn:oasis:names:tc:xliff:document:2.0"

    static func segment(_ source: String) -> String {
        #"<unit id="u"><segment><source>\#(source)</source></segment></unit>"#
    }

    static func validate(_ change: (inout OASIS.XLIFF.Document) throws -> Void) throws {
        var document = OASIS.XLIFF.Document(
            sourceLanguage: try IETF.BCP.`47`.Tag("en"),
            files: [OASIS.XLIFF.File(id: "f", nodes: [.unit(OASIS.XLIFF.Unit(id: "u", source: "A"))])]
        )
        try change(&document)
        try document.validate()
    }

    static func foreign(_ prefix: String?, _ local: String = "x") -> W3C.XML.Element {
        W3C.XML.Element(name: W3C.XML.Name(local: local, prefix: prefix))
    }
}

@Suite struct `XLIFF.Document+Parsing Tests` {

    @Test(
        arguments: [
            ("<file/>", .missingAttribute("id", on: "file")),
            (#"<file id="f" x:id="g" xmlns:x="\#(`XLIFF.Document Tests`.core)"/>"#, .unexpectedAttribute("x:id", on: "file")),
            (#"<file id="f" translate="maybe"/>"#, .invalidValue("maybe", attribute: "translate", on: "file")),
            (#"<file id="f" original="a b"/>"#, .invalidValue("a b", attribute: "original", on: "file")),
            (#"<file id="f" xml:space="keep"/>"#, .invalidValue("keep", attribute: "xml:space", on: "file")),
            (#"<file id="f" name="n"/>"#, .unexpectedAttribute("name", on: "file")),
            (#"<file id="f">text</file>"#, .unexpectedText(in: "file")),
            (#"<file id="f"><skeleton><unit id="u"/></skeleton></file>"#, .unexpectedElement("unit", in: "skeleton")),
            (#"<file id="f"><skeleton xml:lang="en"/></file>"#, .unexpectedAttribute("xml:lang", on: "skeleton")),
            (
                #"<file id="f"><group id="g"><notes><note/></notes><y:x xmlns:y="urn:y"/></group></file>"#,
                .unexpectedElement("y:x", in: "group")
            ),
            (
                #"<file id="f"><unit id="u"><notes><note/></notes><y:x xmlns:y="urn:y"/></unit></file>"#,
                .unexpectedElement("y:x", in: "unit")
            ),
            (#"<file id="f"><notes><unit id="u"/></notes></file>"#, .unexpectedElement("unit", in: "notes")),
            (#"<file id="f"><notes><y:note xmlns:y="urn:y"/></notes></file>"#, .unexpectedElement("y:note", in: "notes")),
            (#"<file id="f"><notes><note><note/></note></notes></file>"#, .unexpectedElement("note", in: "note")),
            (#"<file id="f"><notes><note priority="1.5"/></notes></file>"#, .invalidValue("1.5", attribute: "priority", on: "note")),
            (#"<file id="f"><notes><note priority="+1"/></notes></file>"#, .invalidValue("+1", attribute: "priority", on: "note")),
            (#"<file id="f"><notes><note priority=""/></notes></file>"#, .invalidValue("", attribute: "priority", on: "note")),
            (#"<file id="f"><unit id="u"><segment/></unit></file>"#, .missingElement("source", in: "segment")),
            (
                #"<file id="f"><unit id="u"><originalData><data id="d"><ph id="1"/></data></originalData></unit></file>"#,
                .unexpectedElement("ph", in: "data")
            ),
        ] as [(String, OASIS.XLIFF.Error)]
    )
    func `a file that breaks the structure is refused while it is read`(file: String, error: OASIS.XLIFF.Error) {
        let text = #"<xliff xmlns="\#(`XLIFF.Document Tests`.core)" version="2.1" srcLang="en">\#(file)</xliff>"#
        #expect(throws: error) { try `XLIFF.Document Tests`.parse(text) }
    }

    @Test(
        arguments: [
            (#"<ph id="1">text</ph>"#, .unexpectedText(in: "ph")),
            (#"<ph id="1"><cp hex="0001"/></ph>"#, .unexpectedElement("cp", in: "ph")),
            (#"<segment/>"#, .unexpectedElement("segment", in: "source")),
            (#"<ec startRef="1" dir="ltr"/>"#, .unexpectedAttribute("dir", on: "ec")),
            (#"<ph id="1"/><ph id="1"/>"#, .duplicateIdentifier("1", element: "ph")),
            (#"<ph id="1" canCopy="no"/><ph id="2" copyOf="1"/>"#, .notCopyable("1")),
            (#"<pc id="1" canCopy="no"/><pc id="2" copyOf="1"/>"#, .notCopyable("1")),
            (#"<sc id="1" isolated="yes" canCopy="no"/><sc id="2" isolated="yes" copyOf="1"/>"#, .notCopyable("1")),
            (#"<ec id="1" isolated="yes" canCopy="no"/><ec id="2" isolated="yes" copyOf="1"/>"#, .notCopyable("1")),
            (#"<pc id="1" equivStart="a"/>"#, .unpairedAttribute("equivStart", on: "pc")),
            (#"<pc id="1" equivEnd="a"/>"#, .unpairedAttribute("equivEnd", on: "pc")),
            (#"<ph id="1" type="fmt" subType="bold"/>"#, .invalidValue("bold", attribute: "subType", on: "ph")),
            (#"<ph id="1" type="fmt" subType=":b"/>"#, .invalidValue(":b", attribute: "subType", on: "ph")),
            (#"<ph id="1" type="fmt" subType="my:"/>"#, .invalidValue("my:", attribute: "subType", on: "ph")),
            (#"<ph id="1" type="fmt" subType="m y:b"/>"#, .invalidValue("m y:b", attribute: "subType", on: "ph")),
            (#"<ph id="1" type="fmt" subType="my:b c"/>"#, .invalidValue("my:b c", attribute: "subType", on: "ph")),
            (#"<ph id="1" type="fmt" subType="xlf:var"/>"#, .typeMismatch("1")),
            (#"<ph id="1" type="ui" subType="xlf:b"/>"#, .typeMismatch("1")),
            (#"<ph id="1" type="fmt" subType="xlf:x"/>"#, .invalidValue("xlf:x", attribute: "subType", on: "ph")),
            (#"<mrk id="1" type="mine">A</mrk>"#, .invalidValue("mine", attribute: "type", on: "mrk")),
            (#"<mrk id="1" type="mtc:match" ref="r">A</mrk>"#, .unexpectedAttribute("ref", on: "mrk")),
            (##"<mrk id="1" type="comment" ref="#n=9">A</mrk>"##, .unknownReference("9", attribute: "ref")),
            (#"<mrk id="1" type="comment">A</mrk>"#, .invalidCommentAnnotation("1")),
            (#"<cp hex="0001" xml:lang="en"/>"#, .unexpectedAttribute("xml:lang", on: "cp")),
            (#"<cp hex="0001">x</cp>"#, .unexpectedText(in: "cp")),
            (#"<sc id="1" isolated="yes">x</sc>"#, .unexpectedText(in: "sc")),
            (#"<ec id="1" isolated="yes">x</ec>"#, .unexpectedText(in: "ec")),
            (#"<sm id="1">x</sm><em startRef="1"/>"#, .unexpectedText(in: "sm")),
            (#"<sm id="1"/><em startRef="1">x</em>"#, .unexpectedText(in: "em")),
            (#"<sm id="1"/><em startRef="1" id="2"/>"#, .unexpectedAttribute("id", on: "em")),
            (#"<pc id="1" subFlowsStart="u" subFlowsEnd="v"/>"#, .unknownReference("v", attribute: "subFlowsEnd")),
            (#"<sc id="1" isolated="yes" dataRef="d"/>"#, .unknownReference("d", attribute: "dataRef")),
            (#"<sc id="1" isolated="yes" subFlows="v"/>"#, .unknownReference("v", attribute: "subFlows")),
            (#"<ec id="1" isolated="yes" dataRef="d"/>"#, .unknownReference("d", attribute: "dataRef")),
            (#"<ec id="1" isolated="yes" subFlows="v"/>"#, .unknownReference("v", attribute: "subFlows")),
            (#"<ph id="1" copyOf="a b"/>"#, .invalidValue("a b", attribute: "id", on: "copyOf")),
            (#"<ec id="1" startRef="a b"/>"#, .invalidValue("a b", attribute: "id", on: "ec")),
            (#"<em startRef="a b"/>"#, .invalidValue("a b", attribute: "id", on: "em")),
            (#"<mrk id="a b">A</mrk>"#, .invalidValue("a b", attribute: "id", on: "mrk")),
            (#"<mrk id="1" xml:lang="en">A</mrk>"#, .unexpectedAttribute("xml:lang", on: "mrk")),
            (#"<sc id="1" isolated="yes" subType="my:b"/>"#, .subTypeWithoutType("1")),
            (#"<ec id="1" isolated="yes" subType="my:b"/>"#, .subTypeWithoutType("1")),
            (#"<pc id="1"><ph id="2" subType="my:b"/></pc>"#, .subTypeWithoutType("2")),
            (#"<mrk id="1"><ph id="2" subType="my:b"/></mrk>"#, .subTypeWithoutType("2")),
            (#"<cp hex="110000"/>"#, .invalidValue("110000", attribute: "hex", on: "cp")),
            (#"<cp hex="0041"/>"#, .invalidValue("0041", attribute: "hex", on: "cp")),
            (#"<cp hex="0085"/>"#, .invalidValue("0085", attribute: "hex", on: "cp")),
            (#"<cp hex="00A"/>"#, .invalidValue("00A", attribute: "hex", on: "cp")),
            (#"<cp hex="0000000001"/>"#, .invalidValue("0000000001", attribute: "hex", on: "cp")),
            (#"<cp hex=""/>"#, .invalidValue("", attribute: "hex", on: "cp")),
        ] as [(String, OASIS.XLIFF.Error)]
    )
    func `inline content that breaks a constraint is refused`(source: String, error: OASIS.XLIFF.Error) {
        #expect(throws: error) {
            try `XLIFF.Document Tests`.parse(`XLIFF.Document Tests`.document(`XLIFF.Document Tests`.segment(source), target: false))
        }
    }

    @Test(arguments: ["0000", "001f", "007F", "0080", "0084", "0086", "009F", "D800", "DFFF", "FFFE", "0000FFFF"])
    func `a code point XML discourages or cannot hold is read from cp`(hex: String) throws {
        let document = try `XLIFF.Document Tests`.parse(
            `XLIFF.Document Tests`.document(`XLIFF.Document Tests`.segment(#"<cp hex="\#(hex)"/>"#), target: false)
        )
        let value = try #require(UInt32(hex, radix: 16))
        #expect(document.units[0].parts[0].source.content == [.codePoint(OASIS.XLIFF.CodePoint(value))])
    }

    @Test(arguments: [
        ("xlf:b", "fmt"), ("xlf:i", "fmt"), ("xlf:u", "fmt"), ("xlf:lb", "fmt"), ("xlf:pb", "fmt"), ("xlf:var", "ui"),
        ("my:b", "ui"),
    ])
    func `a subType of XLIFF stands with its type and any other with every type`(subType: String, type: String) {
        #expect(throws: Never.self) {
            try `XLIFF.Document Tests`.parse(
                `XLIFF.Document Tests`.document(
                    `XLIFF.Document Tests`.segment(#"<ph id="1" type="\#(type)" subType="\#(subType)"/>"#),
                    target: false
                )
            )
        }
    }

    @Test
    func `comments inside an empty element and annotations of every kind are read`() throws {
        let document = try `XLIFF.Document Tests`.parse(
            `XLIFF.Document Tests`.document(
                `XLIFF.Document Tests`.segment(
                    #"<ph id="1"><!-- c --></ph><mrk id="2" type="generic">A</mrk><mrk id="3" type="my:t">B</mrk>"#
                ),
                target: false
            )
        )
        #expect(
            document.units[0].parts[0].source.content == [
                .standalone(OASIS.XLIFF.Code.Standalone(id: "1")),
                .annotation(OASIS.XLIFF.Annotation(id: "2", type: .generic, content: [.text("A")])),
                .annotation(OASIS.XLIFF.Annotation(id: "3", type: .custom("my:t"), content: [.text("B")])),
            ]
        )
    }

    @Test(
        arguments: [
            (#"<unit id="u"><notes xml:lang="en"><note/></notes>"#, .unexpectedAttribute("xml:lang", on: "notes")),
            (#"<unit id="u"><notes><note id="a b"/></notes>"#, .invalidValue("a b", attribute: "id", on: "note")),
            (#"<unit id="u"><originalData xml:lang="en"><data id="d"/></originalData>"#, .unexpectedAttribute("xml:lang", on: "originalData")),
            (#"<unit id="u"><originalData><data id="d" xml:lang="en"/></originalData>"#, .unexpectedAttribute("xml:lang", on: "data")),
            (#"<unit id="u"><originalData><data id="a b"/></originalData>"#, .invalidValue("a b", attribute: "id", on: "data")),
            (#"<unit id="u"><originalData><data id="d"><cp hex="0041"/></data></originalData>"#, .invalidValue("0041", attribute: "hex", on: "cp")),
            (#"<unit id="u"><ignorable translate="no"><source/></ignorable>"#, .unexpectedAttribute("translate", on: "ignorable")),
            (#"<unit id="u" type="menu">"#, .invalidValue("menu", attribute: "type", on: "unit")),
            (#"<unit id="u" type="xlf:menu">"#, .invalidValue("xlf:menu", attribute: "type", on: "unit")),
            (
                #"<unit id="u"><originalData><data id="d" xml:space="default"/></originalData>"#,
                .invalidValue("default", attribute: "xml:space", on: "data")
            ),
            (#"<unit id="u"><notes><note priority="0"/></notes>"#, .invalidValue("0", attribute: "priority", on: "note")),
            (#"<unit id="u"><notes><note priority="11"/></notes>"#, .invalidValue("11", attribute: "priority", on: "note")),
        ] as [(String, OASIS.XLIFF.Error)]
    )
    func `a unit with a value outside its range is refused`(opening: String, error: OASIS.XLIFF.Error) {
        #expect(throws: error) {
            try `XLIFF.Document Tests`.parse(
                `XLIFF.Document Tests`.document(opening + "<segment><source>A</source></segment></unit>", target: false)
            )
        }
    }

    @Test(
        arguments: [
            (#"state="final" subState="done""#, .invalidValue("done", attribute: "subState", on: "segment")),
            (#"state="final""#, .stateWithoutTarget(.final)),
            (#"state="translated""#, .stateWithoutTarget(.translated)),
        ] as [(String, OASIS.XLIFF.Error)]
    )
    func `a segment's state asks for a target and its subState for a prefix`(attributes: String, error: OASIS.XLIFF.Error) {
        #expect(throws: error) {
            try `XLIFF.Document Tests`.parse(
                `XLIFF.Document Tests`.document(
                    "<unit id=\"u\"><segment \(attributes)><source>A</source></segment></unit>",
                    target: false
                )
            )
        }
    }

    @Test
    func `a target asks for the target language of the document`() {
        let part = OASIS.XLIFF.Unit.Part.segment(
            OASIS.XLIFF.Segment(source: OASIS.XLIFF.Source("a"), target: OASIS.XLIFF.Target("b"))
        )
        #expect(throws: OASIS.XLIFF.Error.missingTargetLanguage) {
            try `XLIFF.Document Tests`.validate(parts: [part], target: false)
        }
    }

    @Test
    func `a prefix no element declares is refused on an element and on an attribute`() {
        #expect(throws: OASIS.XLIFF.Error.undeclaredPrefix("y")) {
            try `XLIFF.Document Tests`.validate { $0.files[0].extensions.elements = [`XLIFF.Document Tests`.foreign("y")] }
        }
        #expect(throws: OASIS.XLIFF.Error.undeclaredPrefix("y")) {
            try `XLIFF.Document Tests`.validate {
                $0.files[0].extensions.attributes = [W3C.XML.Attribute(name: W3C.XML.Name(local: "a", prefix: "y"), value: "")]
            }
        }
    }

    @Test
    func `an extension stands only where XLIFF lets it and never in the core namespace`() {
        let y = [W3C.XML.Namespace(prefix: "y", uri: "urn:y")]
        let element = OASIS.XLIFF.Extensions(namespaces: y, elements: [`XLIFF.Document Tests`.foreign("y")])
        #expect(throws: OASIS.XLIFF.Error.unexpectedElement("y:x", in: "xliff")) {
            try `XLIFF.Document Tests`.validate { $0.extensions = element }
        }
        #expect(throws: Never.self) { try `XLIFF.Document Tests`.validate { $0.files[0].extensions = element } }
        #expect(throws: OASIS.XLIFF.Error.unexpectedElement("y:x", in: "note")) {
            try `XLIFF.Document Tests`.validate { $0.files[0].notes = [OASIS.XLIFF.Note("n", extensions: element)] }
        }
        #expect(throws: OASIS.XLIFF.Error.unexpectedElement("y:x", in: "ph")) {
            try `XLIFF.Document Tests`.validate(
                source: [.standalone(OASIS.XLIFF.Code.Standalone(id: "1", extensions: element))]
            )
        }
        #expect(throws: OASIS.XLIFF.Error.unexpectedElement("y:x", in: "mrk")) {
            try `XLIFF.Document Tests`.validate(source: [.annotation(OASIS.XLIFF.Annotation(id: "1", extensions: element))])
        }
        #expect(throws: OASIS.XLIFF.Error.unexpectedElement("x", in: "file")) {
            try `XLIFF.Document Tests`.validate { $0.files[0].extensions.elements = [`XLIFF.Document Tests`.foreign(nil)] }
        }
        let bound = W3C.XML.Namespace(prefix: "x", uri: "urn:oasis:names:tc:xliff:document:2.0")
        #expect(throws: OASIS.XLIFF.Error.unexpectedElement("x:x", in: "file")) {
            try `XLIFF.Document Tests`.validate {
                $0.files[0].extensions = OASIS.XLIFF.Extensions(
                    namespaces: [bound],
                    elements: [`XLIFF.Document Tests`.foreign("x")]
                )
            }
        }
        #expect(throws: OASIS.XLIFF.Error.unexpectedElement("x:x", in: "skeleton")) {
            try `XLIFF.Document Tests`.validate {
                $0.files[0].skeleton = OASIS.XLIFF.Skeleton(
                    namespaces: [bound],
                    content: [.element(`XLIFF.Document Tests`.foreign("x"))]
                )
            }
        }
        #expect(throws: OASIS.XLIFF.Error.unexpectedAttribute("a", on: "file")) {
            try `XLIFF.Document Tests`.validate {
                $0.files[0].extensions.attributes = [W3C.XML.Attribute(name: W3C.XML.Name(local: "a"), value: "")]
            }
        }
    }

    @Test
    func `a character XML cannot hold is refused in every text that is not content`() {
        let bad = "\u{1}"
        let refused: [(String, OASIS.XLIFF.Inline)] = [
            ("ph", .standalone(OASIS.XLIFF.Code.Standalone(id: "1", display: bad))),
            ("ph", .standalone(OASIS.XLIFF.Code.Standalone(id: "1", equivalent: bad))),
            ("pc", .spanning(OASIS.XLIFF.Code.Spanning(id: "1", displayStart: bad))),
            ("pc", .spanning(OASIS.XLIFF.Code.Spanning(id: "1", displayEnd: bad))),
            ("sc", .start(OASIS.XLIFF.Code.Start(id: "1", isolated: true, display: bad))),
            ("sc", .start(OASIS.XLIFF.Code.Start(id: "1", isolated: true, equivalent: bad))),
            ("ec", .end(OASIS.XLIFF.Code.End(id: "1", isolated: true, display: bad))),
            ("ec", .end(OASIS.XLIFF.Code.End(id: "1", isolated: true, equivalent: bad))),
            ("mrk", .annotation(OASIS.XLIFF.Annotation(id: "1", reference: bad))),
            ("sm", .annotationStart(OASIS.XLIFF.Annotation.Start(id: "1", value: bad))),
        ]
        for (element, item) in refused {
            #expect(throws: OASIS.XLIFF.Error.invalidCharacter(in: element)) {
                try `XLIFF.Document Tests`.validate(source: [item])
            }
        }
        #expect(throws: OASIS.XLIFF.Error.invalidCharacter(in: "note")) {
            try `XLIFF.Document Tests`.validate { $0.files[0].notes = [OASIS.XLIFF.Note(bad)] }
        }
        #expect(throws: OASIS.XLIFF.Error.invalidCharacter(in: "note")) {
            try `XLIFF.Document Tests`.validate { $0.files[0].notes = [OASIS.XLIFF.Note("n", category: bad)] }
        }
        #expect(throws: OASIS.XLIFF.Error.invalidCharacter(in: "unit")) {
            try `XLIFF.Document Tests`.validate {
                var unit = OASIS.XLIFF.Unit(id: "u", source: "A")
                unit.name = bad
                $0.files[0].nodes = [.unit(unit)]
            }
        }
    }

    @Test
    func `text and CDATA beside each other in a skeleton become one text`() throws {
        let document = try `XLIFF.Document Tests`.parse(
            """
            <xliff xmlns="\(`XLIFF.Document Tests`.core)" xmlns:y="urn:y" version="2.1" srcLang="en"><file id="f">\
            <skeleton>a<![CDATA[<b>]]><!-- c -->d<y:x/>e</skeleton>\
            \(`XLIFF.Document Tests`.segment("A"))</file></xliff>
            """
        )
        let element = W3C.XML.Element(
            name: W3C.XML.Name(local: "x", prefix: "y"),
            namespaces: [W3C.XML.Namespace(prefix: "y", uri: "urn:y")]
        )
        #expect(document.files[0].skeleton?.content == [.text("a<b>d"), .element(element), .text("e")])
    }

    @Test
    func `an extension element takes along each namespace that it, its attributes and its children use`() throws {
        let document = try `XLIFF.Document Tests`.parse(
            """
            <x:xliff xmlns:x="\(`XLIFF.Document Tests`.core)" xmlns="urn:default" xmlns:a="urn:a" xmlns:b="urn:b" \
            xmlns:c="urn:c" xmlns:unused="urn:unused" version="2.1" srcLang="en"><x:file id="f">\
            <a:e b:k="1"><c:i/><d/></a:e>\
            <x:unit id="u"><x:segment><x:source>A</x:source></x:segment></x:unit></x:file></x:xliff>
            """
        )
        let element = try #require(document.files[0].extensions.elements.first)
        #expect(
            element.namespaces == [
                W3C.XML.Namespace(uri: "urn:default"), W3C.XML.Namespace(prefix: "a", uri: "urn:a"),
                W3C.XML.Namespace(prefix: "b", uri: "urn:b"), W3C.XML.Namespace(prefix: "c", uri: "urn:c"),
            ]
        )
    }
}
