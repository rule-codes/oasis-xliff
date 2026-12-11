public import W3C_XML

extension OASIS.XLIFF {

    @frozen public struct Ignorable: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier?

        public var namespaces: [W3C.XML.Namespace]

        public var source: OASIS.XLIFF.Source

        public var target: OASIS.XLIFF.Target?

        public init(
            id: OASIS.XLIFF.Identifier? = nil,
            namespaces: [W3C.XML.Namespace] = [],
            source: OASIS.XLIFF.Source,
            target: OASIS.XLIFF.Target? = nil
        ) {
            self.id = id
            self.namespaces = namespaces
            self.source = source
            self.target = target
        }
    }
}
