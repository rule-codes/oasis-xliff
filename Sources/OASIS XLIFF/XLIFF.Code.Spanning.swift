import Product_Macro

extension OASIS.XLIFF.Code {

    @Memberwise
    @frozen public struct Spanning: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier

        public var canCopy: Bool?

        public var canDelete: Bool?

        public var canOverlap: Bool?

        public var canReorder: Reorder?

        public var copyOf: OASIS.XLIFF.Identifier?

        public var displayStart: String?

        public var displayEnd: String?

        public var equivalentStart: String?

        public var equivalentEnd: String?

        public var dataStart: OASIS.XLIFF.Identifier?

        public var dataEnd: OASIS.XLIFF.Identifier?

        public var subFlowsStart: [OASIS.XLIFF.Identifier]?

        public var subFlowsEnd: [OASIS.XLIFF.Identifier]?

        public var type: Kind?

        public var subType: String?

        public var direction: OASIS.XLIFF.Direction?

        public var extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions()

        public var content: [OASIS.XLIFF.Inline] = []
    }
}
