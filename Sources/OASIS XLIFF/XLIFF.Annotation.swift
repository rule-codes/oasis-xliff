extension OASIS.XLIFF {

    @frozen public struct Annotation: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier

        public var translate: Bool?

        public var type: Kind?

        public var reference: String?

        public var value: String?

        public var extensions: OASIS.XLIFF.Extensions

        public var content: [OASIS.XLIFF.Inline]

        public init(
            id: OASIS.XLIFF.Identifier,
            translate: Bool? = nil,
            type: Kind? = nil,
            reference: String? = nil,
            value: String? = nil,
            extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions(),
            content: [OASIS.XLIFF.Inline] = []
        ) {
            self.id = id
            self.translate = translate
            self.type = type
            self.reference = reference
            self.value = value
            self.extensions = extensions
            self.content = content
        }
    }
}
