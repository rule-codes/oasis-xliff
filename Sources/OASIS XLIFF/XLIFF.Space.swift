extension OASIS.XLIFF {

    @frozen public enum Space: String, Hashable, CaseIterable {

        case `default`

        case preserve
    }
}

extension OASIS.XLIFF.Space: CustomStringConvertible {

    public var description: String { rawValue }
}
