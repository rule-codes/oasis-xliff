extension OASIS.XLIFF.Code {

    @frozen public enum Reorder: String, Hashable, CaseIterable {

        case yes

        case firstNo

        case no
    }
}

extension OASIS.XLIFF.Code.Reorder: CustomStringConvertible {

    public var description: String { rawValue }
}
