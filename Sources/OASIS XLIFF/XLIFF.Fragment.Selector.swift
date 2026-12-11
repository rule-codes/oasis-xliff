extension OASIS.XLIFF.Fragment {

    @frozen public struct Selector: Sendable, Hashable {

        public let prefix: String?

        public let id: OASIS.XLIFF.Identifier

        public init(prefix: String?, id: OASIS.XLIFF.Identifier) {
            self.prefix = prefix
            self.id = id
        }
    }
}
