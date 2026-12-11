public import W3C_XML

extension OASIS.XLIFF {

    @frozen public struct Data: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier

        public var direction: OASIS.XLIFF.Direction?

        public var space: OASIS.XLIFF.Space?

        public var namespaces: [W3C.XML.Namespace]

        public var content: [OASIS.XLIFF.Inline]

        public init(
            id: OASIS.XLIFF.Identifier,
            direction: OASIS.XLIFF.Direction? = nil,
            space: OASIS.XLIFF.Space? = nil,
            namespaces: [W3C.XML.Namespace] = [],
            content: [OASIS.XLIFF.Inline] = []
        ) {
            self.id = id
            self.direction = direction
            self.space = space
            self.namespaces = namespaces
            self.content = content
        }
    }
}
