extension OASIS.XLIFF.Code {

    @frozen public struct End: Sendable, Hashable {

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

        public var extensions: OASIS.XLIFF.Extensions

        public init(
            id: OASIS.XLIFF.Identifier? = nil,
            startReference: OASIS.XLIFF.Identifier? = nil,
            isolated: Bool? = nil,
            canCopy: Bool? = nil,
            canDelete: Bool? = nil,
            canOverlap: Bool? = nil,
            canReorder: Reorder? = nil,
            copyOf: OASIS.XLIFF.Identifier? = nil,
            display: String? = nil,
            equivalent: String? = nil,
            data: OASIS.XLIFF.Identifier? = nil,
            subFlows: [OASIS.XLIFF.Identifier]? = nil,
            type: Kind? = nil,
            subType: String? = nil,
            direction: OASIS.XLIFF.Direction? = nil,
            extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions()
        ) {
            self.id = id
            self.startReference = startReference
            self.isolated = isolated
            self.canCopy = canCopy
            self.canDelete = canDelete
            self.canOverlap = canOverlap
            self.canReorder = canReorder
            self.copyOf = copyOf
            self.display = display
            self.equivalent = equivalent
            self.data = data
            self.subFlows = subFlows
            self.type = type
            self.subType = subType
            self.direction = direction
            self.extensions = extensions
        }
    }
}
