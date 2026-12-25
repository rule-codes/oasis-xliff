import Product_Macro
public import W3C_XML

extension OASIS.XLIFF {

    @Memberwise
    @frozen public struct Data: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier

        public var direction: OASIS.XLIFF.Direction?

        public var space: OASIS.XLIFF.Space?

        public var namespaces: [W3C.XML.Namespace] = []

        public var content: [OASIS.XLIFF.Inline] = []
    }
}
