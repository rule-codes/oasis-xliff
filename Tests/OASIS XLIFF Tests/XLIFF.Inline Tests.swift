import OASIS_XLIFF
import Testing

@Suite struct `XLIFF.Inline Tests` {

    @Test(
        arguments: [
            ("", []),
            ("a", [.text("a")]),
            ("\u{1}", [.codePoint(OASIS.XLIFF.CodePoint(1))]),
            ("a\u{1}", [.text("a"), .codePoint(OASIS.XLIFF.CodePoint(1))]),
            ("\u{1}é😀", [.codePoint(OASIS.XLIFF.CodePoint(1)), .text("é😀")]),
            (
                "a\u{1}\u{2}b\u{FFFE}c",
                [
                    .text("a"), .codePoint(OASIS.XLIFF.CodePoint(1)), .codePoint(OASIS.XLIFF.CodePoint(2)), .text("b"),
                    .codePoint(OASIS.XLIFF.CodePoint(0xFFFE)), .text("c"),
                ]
            ),
        ] as [(String, [OASIS.XLIFF.Inline])]
    )
    func `text is cut at each character XML cannot hold and loses nothing`(text: String, content: [OASIS.XLIFF.Inline]) {
        #expect(OASIS.XLIFF.Inline.content(text) == content)
        #expect(OASIS.XLIFF.Source(text).text == text)
    }
}
