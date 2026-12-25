public import IETF_BCP_47
import Product_Macro

extension OASIS.XLIFF {

    @Memberwise
    @frozen public struct Group: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier

        public var name: String?

        public var canResegment: Bool?

        public var translate: Bool?

        public var sourceDirection: OASIS.XLIFF.Direction?

        public var targetDirection: OASIS.XLIFF.Direction?

        public var space: OASIS.XLIFF.Space?

        public var language: IETF.BCP.`47`.Tag?

        public var type: String?

        public var extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions()

        public var notes: [OASIS.XLIFF.Note] = []

        public var nodes: [OASIS.XLIFF.Node] = []
    }
}
