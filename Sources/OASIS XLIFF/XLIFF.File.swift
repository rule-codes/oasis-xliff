public import IETF_BCP_47
public import IETF_RFC_3987
import Product_Macro

extension OASIS.XLIFF {

    @Memberwise
    @frozen public struct File: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier

        public var original: IETF.RFC.`3987`.IRI.Reference?

        public var canResegment: Bool?

        public var translate: Bool?

        public var sourceDirection: OASIS.XLIFF.Direction?

        public var targetDirection: OASIS.XLIFF.Direction?

        public var space: OASIS.XLIFF.Space?

        public var language: IETF.BCP.`47`.Tag?

        public var skeleton: OASIS.XLIFF.Skeleton?

        public var extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions()

        public var notes: [OASIS.XLIFF.Note] = []

        public var nodes: [OASIS.XLIFF.Node]
    }
}

extension OASIS.XLIFF.File {

    public var units: [OASIS.XLIFF.Unit] { nodes.units }
}
