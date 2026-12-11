public import IETF_BCP_47
public import W3C_XML

extension OASIS.XLIFF {

    @frozen public struct Target: Sendable, Hashable {

        public var language: IETF.BCP.`47`.Tag?

        public var space: OASIS.XLIFF.Space?

        public var order: UInt?

        public var namespaces: [W3C.XML.Namespace]

        public var content: [OASIS.XLIFF.Inline]

        public init(
            language: IETF.BCP.`47`.Tag? = nil,
            space: OASIS.XLIFF.Space? = nil,
            order: UInt? = nil,
            namespaces: [W3C.XML.Namespace] = [],
            content: [OASIS.XLIFF.Inline] = []
        ) {
            self.language = language
            self.space = space
            self.order = order
            self.namespaces = namespaces
            self.content = content
        }

        public init(_ text: String) {
            self.init(content: OASIS.XLIFF.Inline.content(text))
        }
    }
}

extension OASIS.XLIFF.Target {

    public var text: String { content.plainText }
}
