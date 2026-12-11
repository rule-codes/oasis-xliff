extension OASIS.XLIFF {

    @frozen public enum Space: String, Sendable, Hashable, CaseIterable {

        case `default`

        case preserve
    }
}

extension OASIS.XLIFF.Space: CustomStringConvertible {

    public var description: String { rawValue }
}
