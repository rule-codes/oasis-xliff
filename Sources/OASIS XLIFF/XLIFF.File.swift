public import IETF_BCP_47
public import IETF_RFC_3987

extension OASIS.XLIFF {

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

        public var extensions: OASIS.XLIFF.Extensions

        public var notes: [OASIS.XLIFF.Note]

        public var nodes: [OASIS.XLIFF.Node]

        public init(
            id: OASIS.XLIFF.Identifier,
            original: IETF.RFC.`3987`.IRI.Reference? = nil,
            canResegment: Bool? = nil,
            translate: Bool? = nil,
            sourceDirection: OASIS.XLIFF.Direction? = nil,
            targetDirection: OASIS.XLIFF.Direction? = nil,
            space: OASIS.XLIFF.Space? = nil,
            language: IETF.BCP.`47`.Tag? = nil,
            skeleton: OASIS.XLIFF.Skeleton? = nil,
            extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions(),
            notes: [OASIS.XLIFF.Note] = [],
            nodes: [OASIS.XLIFF.Node]
        ) {
            self.id = id
            self.original = original
            self.canResegment = canResegment
            self.translate = translate
            self.sourceDirection = sourceDirection
            self.targetDirection = targetDirection
            self.space = space
            self.language = language
            self.skeleton = skeleton
            self.extensions = extensions
            self.notes = notes
            self.nodes = nodes
        }
    }
}

extension OASIS.XLIFF.File {

    public var units: [OASIS.XLIFF.Unit] { nodes.units }
}
