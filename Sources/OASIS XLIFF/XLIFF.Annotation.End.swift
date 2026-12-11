extension OASIS.XLIFF.Annotation {

    @frozen public struct End: Sendable, Hashable {

        public var startReference: OASIS.XLIFF.Identifier

        public init(startReference: OASIS.XLIFF.Identifier) {
            self.startReference = startReference
        }
    }
}
