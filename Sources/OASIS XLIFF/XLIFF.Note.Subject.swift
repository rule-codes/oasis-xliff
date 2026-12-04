extension OASIS.XLIFF.Note {

    public enum Subject: String, Sendable, Hashable, CaseIterable {

        case source

        case target
    }
}

extension OASIS.XLIFF.Note.Subject: CustomStringConvertible {

    public var description: String { rawValue }
}
