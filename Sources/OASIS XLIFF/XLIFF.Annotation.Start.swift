import Product_Macro

extension OASIS.XLIFF.Annotation {

    @Memberwise
    @frozen public struct Start: Hashable {

        public var id: OASIS.XLIFF.Identifier

        public var translate: Bool?

        public var type: Kind?

        public var reference: String?

        public var value: String?

        public var extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions()
    }
}
