import Product_Macro

extension OASIS.XLIFF.Code {

    @Memberwise
    @frozen public struct End: Hashable {

        public var id: OASIS.XLIFF.Identifier?

        public var startReference: OASIS.XLIFF.Identifier?

        public var isolated: Bool?

        public var canCopy: Bool?

        public var canDelete: Bool?

        public var canOverlap: Bool?

        public var canReorder: Reorder?

        public var copyOf: OASIS.XLIFF.Identifier?

        public var display: String?

        public var equivalent: String?

        public var data: OASIS.XLIFF.Identifier?

        public var subFlows: [OASIS.XLIFF.Identifier]?

        public var type: Kind?

        public var subType: String?

        public var direction: OASIS.XLIFF.Direction?

        public var extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions()
    }
}
