import OASIS_XLIFF
import Testing

extension `XLIFF.Document Tests` {

    static func written(_ document: OASIS.XLIFF.Document) throws -> String {
        String(decoding: try document.bytes, as: UTF8.self)
    }

    static func written(_ content: [OASIS.XLIFF.Inline]) throws -> String {
        let segment = OASIS.XLIFF.Segment(source: OASIS.XLIFF.Source(content: content))
        let document = OASIS.XLIFF.Document(
            sourceLanguage: try IETF.BCP.`47`.Tag("en"),
            files: [OASIS.XLIFF.File(id: "f", nodes: [.unit(OASIS.XLIFF.Unit(id: "u", parts: [.segment(segment)]))])]
        )
        let text = try written(document)
        let start = try #require(text.firstRange(of: "<source>"))
        let end = try #require(text.firstRange(of: "</source>"))
        return String(text[start.upperBound..<end.lowerBound])
    }
}

@Suite struct `XLIFF.Document+Bytes Tests` {

    @Test
    func `every attribute of the structural elements is written in a fixed order and read back`() throws {
        let text = """
            <?xml version="1.0" encoding="UTF-8"?><xliff xmlns="urn:oasis:names:tc:xliff:document:2.0" \
            xmlns:my="urn:my" version="2.1" srcLang="en" trgLang="nl" xml:lang="en" xml:space="default" my:a="0">
              <file id="f" canResegment="yes" original="a.txt" translate="no" srcDir="ltr" trgDir="rtl" \
            xml:lang="en" xml:space="preserve" my:a="1">
                <skeleton href="s.skl"/>
                <my:x xmlns:my="urn:my"/>
                <notes>
                  <note id="n" appliesTo="target" category="c" priority="10" my:a="2">Note</note>
                  <note/>
                </notes>
                <group id="g" name="G" canResegment="no" translate="yes" srcDir="rtl" trgDir="auto" type="my:g" \
            xml:lang="en" xml:space="default" my:a="3">
                  <my:y xmlns:my="urn:my"/>
                  <notes>
                    <note>Group note</note>
                  </notes>
                  <unit id="u" name="U" canResegment="yes" translate="yes" srcDir="auto" trgDir="ltr" type="my:u" \
            xml:space="preserve" my:a="4">
                    <my:z xmlns:my="urn:my"/>
                    <notes>
                      <note>Unit note</note>
                    </notes>
                    <originalData>
                      <data id="d" dir="rtl" xml:space="preserve">x<cp hex="0003"/></data>
                    </originalData>
                    <segment id="s" canResegment="no" state="final" subState="my:s">
                      <source xml:lang="en" xml:space="preserve">A</source>
                      <target xml:lang="nl" xml:space="default" order="2">B</target>
                    </segment>
                    <ignorable id="i">
                      <source> </source>
                      <target xml:lang="nl" order="1">-</target>
                    </ignorable>
                  </unit>
                </group>
              </file>
            </xliff>
            """
        let document = try `XLIFF.Document Tests`.parse(text)
        #expect(try `XLIFF.Document Tests`.written(document) == text)
    }

    @Test
    func `every attribute of the inline elements is written in a fixed order`() throws {
        let content: [OASIS.XLIFF.Inline] = [
            .standalone(
                OASIS.XLIFF.Code.Standalone(
                    id: "1",
                    canCopy: false,
                    canDelete: false,
                    canReorder: .no,
                    copyOf: "0",
                    display: "d",
                    equivalent: "e",
                    data: "a",
                    subFlows: ["u", "v"],
                    type: .image,
                    subType: "my:t"
                )
            ),
            .spanning(
                OASIS.XLIFF.Code.Spanning(
                    id: "2",
                    canCopy: true,
                    canDelete: true,
                    canOverlap: false,
                    canReorder: .yes,
                    copyOf: "0",
                    displayStart: "d",
                    displayEnd: "D",
                    equivalentStart: "e",
                    equivalentEnd: "E",
                    dataStart: "a",
                    dataEnd: "b",
                    subFlowsStart: ["u"],
                    subFlowsEnd: ["v"],
                    type: .link,
                    subType: "my:t",
                    direction: .rtl,
                    content: [.text("x")]
                )
            ),
            .start(
                OASIS.XLIFF.Code.Start(
                    id: "3",
                    isolated: false,
                    canCopy: false,
                    canDelete: false,
                    canOverlap: true,
                    canReorder: .firstNo,
                    copyOf: "0",
                    display: "d",
                    equivalent: "e",
                    data: "a",
                    subFlows: ["u"],
                    type: .quote,
                    subType: "my:t",
                    direction: .ltr
                )
            ),
            .end(
                OASIS.XLIFF.Code.End(
                    id: "4",
                    startReference: "3",
                    isolated: true,
                    canCopy: false,
                    canDelete: false,
                    canOverlap: true,
                    canReorder: .no,
                    copyOf: "0",
                    display: "d",
                    equivalent: "e",
                    data: "b",
                    subFlows: ["v"],
                    type: .other,
                    subType: "my:t",
                    direction: .auto
                )
            ),
            .annotation(
                OASIS.XLIFF.Annotation(
                    id: "5",
                    translate: false,
                    type: .custom("my:t"),
                    reference: "r",
                    value: "v",
                    content: [.text("y")]
                )
            ),
            .annotationStart(OASIS.XLIFF.Annotation.Start(id: "6", translate: true, type: .generic, reference: "r", value: "v")),
            .annotationEnd(OASIS.XLIFF.Annotation.End(startReference: "6")),
            .codePoint(OASIS.XLIFF.CodePoint(0x1F)),
        ]
        #expect(
            try `XLIFF.Document Tests`.written(content) == """
                <ph id="1" canCopy="no" canDelete="no" canReorder="no" copyOf="0" disp="d" equiv="e" dataRef="a" \
                subFlows="u v" type="image" subType="my:t"/>\
                <pc id="2" canCopy="yes" canDelete="yes" canOverlap="no" canReorder="yes" copyOf="0" dispStart="d" \
                dispEnd="D" equivStart="e" equivEnd="E" dataRefStart="a" dataRefEnd="b" subFlowsStart="u" subFlowsEnd="v" \
                type="link" subType="my:t" dir="rtl">x</pc>\
                <sc id="3" isolated="no" canCopy="no" canDelete="no" canOverlap="yes" canReorder="firstNo" copyOf="0" \
                disp="d" equiv="e" dataRef="a" subFlows="u" type="quote" subType="my:t" dir="ltr"/>\
                <ec id="4" startRef="3" isolated="yes" canCopy="no" canDelete="no" canOverlap="yes" canReorder="no" \
                copyOf="0" disp="d" equiv="e" dataRef="b" subFlows="v" type="other" subType="my:t" dir="auto"/>\
                <mrk id="5" translate="no" type="my:t" ref="r" value="v">y</mrk>\
                <sm id="6" translate="yes" type="generic" ref="r" value="v"/><em startRef="6"/><cp hex="001F"/>
                """
        )
    }

    @Test
    func `a character XML cannot hold is written as cp, also from text put together by hand`() throws {
        #expect(try `XLIFF.Document Tests`.written([.text("a\u{1}b")]) == #"a<cp hex="0001"/>b"#)
    }
}

extension `XLIFF.Document+Bytes Tests` {

    @Test
    func `a value XML cannot hold is refused instead of written`() throws {
        var document = try `XLIFF.Document Tests`.parse(`XLIFF.Document Tests`.document(#"<unit id="u"><segment><source>A</source></segment></unit>"#, target: false))
        document.files[0].extensions.attributes = [W3C.XML.Attribute(name: "a", value: "\u{1}")]
        #expect(throws: W3C.XML.Encode.Error.character("\u{1}")) { try document.bytes }
    }
}
