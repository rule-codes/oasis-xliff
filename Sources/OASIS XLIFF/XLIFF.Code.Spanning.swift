extension OASIS.XLIFF.Code {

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

        public var extensions: OASIS.XLIFF.Extensions

        public var content: [OASIS.XLIFF.Inline]

        public init(
            id: OASIS.XLIFF.Identifier,
            canCopy: Bool? = nil,
            canDelete: Bool? = nil,
            canOverlap: Bool? = nil,
            canReorder: Reorder? = nil,
            copyOf: OASIS.XLIFF.Identifier? = nil,
            displayStart: String? = nil,
            displayEnd: String? = nil,
            equivalentStart: String? = nil,
            equivalentEnd: String? = nil,
            dataStart: OASIS.XLIFF.Identifier? = nil,
            dataEnd: OASIS.XLIFF.Identifier? = nil,
            subFlowsStart: [OASIS.XLIFF.Identifier]? = nil,
            subFlowsEnd: [OASIS.XLIFF.Identifier]? = nil,
            type: Kind? = nil,
            subType: String? = nil,
            direction: OASIS.XLIFF.Direction? = nil,
            extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions(),
            content: [OASIS.XLIFF.Inline] = []
        ) {
            self.id = id
            self.canCopy = canCopy
            self.canDelete = canDelete
            self.canOverlap = canOverlap
            self.canReorder = canReorder
            self.copyOf = copyOf
            self.displayStart = displayStart
            self.displayEnd = displayEnd
            self.equivalentStart = equivalentStart
            self.equivalentEnd = equivalentEnd
            self.dataStart = dataStart
            self.dataEnd = dataEnd
            self.subFlowsStart = subFlowsStart
            self.subFlowsEnd = subFlowsEnd
            self.type = type
            self.subType = subType
            self.direction = direction
            self.extensions = extensions
            self.content = content
        }
    }
}
