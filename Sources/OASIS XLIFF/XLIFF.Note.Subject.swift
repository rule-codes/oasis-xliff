extension OASIS.XLIFF.Note {

    @frozen public enum Subject: String, Sendable, Hashable, CaseIterable {

        case source

        case target
    }
}

extension OASIS.XLIFF.Note.Subject: CustomStringConvertible {

    public var description: String { rawValue }
}
