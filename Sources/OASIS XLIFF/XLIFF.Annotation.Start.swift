extension OASIS.XLIFF.Annotation {

    @frozen public struct Start: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier

        public var translate: Bool?

        public var type: Kind?

        public var reference: String?

        public var value: String?

        public var extensions: OASIS.XLIFF.Extensions

        public init(
            id: OASIS.XLIFF.Identifier,
            translate: Bool? = nil,
            type: Kind? = nil,
            reference: String? = nil,
            value: String? = nil,
            extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions()
        ) {
            self.id = id
            self.translate = translate
            self.type = type
            self.reference = reference
            self.value = value
            self.extensions = extensions
        }
    }
}
