extension OASIS.XLIFF.Code {

    @frozen public enum Kind: String, Sendable, Hashable, CaseIterable {

        case fmt

        case ui

        case quote

        case link

        case image

        case other
    }
}

extension OASIS.XLIFF.Code.Kind: CustomStringConvertible {

    public var description: String { rawValue }
}
