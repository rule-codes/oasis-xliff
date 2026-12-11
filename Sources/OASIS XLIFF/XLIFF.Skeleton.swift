public import IETF_RFC_3987
public import W3C_XML

extension OASIS.XLIFF {

    @frozen public struct Skeleton: Sendable, Hashable {

        public var href: IETF.RFC.`3987`.IRI.Reference?

        public var namespaces: [W3C.XML.Namespace]

        public var content: [W3C.XML.Content]

        public init(
            href: IETF.RFC.`3987`.IRI.Reference? = nil,
            namespaces: [W3C.XML.Namespace] = [],
            content: [W3C.XML.Content] = []
        ) {
            self.href = href
            self.namespaces = namespaces
            self.content = content
        }
    }
}
