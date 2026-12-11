public import W3C_XML

extension OASIS.XLIFF {

    @frozen public struct Segment: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier?

        public var canResegment: Bool?

        public var state: OASIS.XLIFF.State?

        public var subState: String?

        public var namespaces: [W3C.XML.Namespace]

        public var source: OASIS.XLIFF.Source

        public var target: OASIS.XLIFF.Target?

        public init(
            id: OASIS.XLIFF.Identifier? = nil,
            canResegment: Bool? = nil,
            state: OASIS.XLIFF.State? = nil,
            subState: String? = nil,
            namespaces: [W3C.XML.Namespace] = [],
            source: OASIS.XLIFF.Source,
            target: OASIS.XLIFF.Target? = nil
        ) {
            self.id = id
            self.canResegment = canResegment
            self.state = state
            self.subState = subState
            self.namespaces = namespaces
            self.source = source
            self.target = target
        }
    }
}
