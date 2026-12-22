extension OASIS.XLIFF {

    @frozen public enum Direction: String, Hashable, CaseIterable {

        case ltr

        case rtl

        case auto
    }
}

extension OASIS.XLIFF.Direction: CustomStringConvertible {

    public var description: String { rawValue }
}
