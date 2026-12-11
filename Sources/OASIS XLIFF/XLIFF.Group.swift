public import IETF_BCP_47

extension OASIS.XLIFF {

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

        public var extensions: OASIS.XLIFF.Extensions

        public var notes: [OASIS.XLIFF.Note]

        public var nodes: [OASIS.XLIFF.Node]

        public init(
            id: OASIS.XLIFF.Identifier,
            name: String? = nil,
            canResegment: Bool? = nil,
            translate: Bool? = nil,
            sourceDirection: OASIS.XLIFF.Direction? = nil,
            targetDirection: OASIS.XLIFF.Direction? = nil,
            space: OASIS.XLIFF.Space? = nil,
            language: IETF.BCP.`47`.Tag? = nil,
            type: String? = nil,
            extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions(),
            notes: [OASIS.XLIFF.Note] = [],
            nodes: [OASIS.XLIFF.Node] = []
        ) {
            self.id = id
            self.name = name
            self.canResegment = canResegment
            self.translate = translate
            self.sourceDirection = sourceDirection
            self.targetDirection = targetDirection
            self.space = space
            self.language = language
            self.type = type
            self.extensions = extensions
            self.notes = notes
            self.nodes = nodes
        }
    }
}
