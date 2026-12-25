import Product_Macro
public import W3C_XML

extension OASIS.XLIFF {

    @Memberwise
    @frozen public struct Segment: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier?

        public var canResegment: Bool?

        public var state: OASIS.XLIFF.State?

        public var subState: String?

        public var namespaces: [W3C.XML.Namespace] = []

        public var source: OASIS.XLIFF.Source

        public var target: OASIS.XLIFF.Target?
    }
}
