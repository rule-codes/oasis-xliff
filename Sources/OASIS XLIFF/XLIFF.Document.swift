public import IETF_BCP_47
public import W3C_XML

extension OASIS.XLIFF {

    @frozen public struct Document: Sendable, Hashable {

        public var version: OASIS.XLIFF.Version

        public var sourceLanguage: IETF.BCP.`47`.Tag

        public var targetLanguage: IETF.BCP.`47`.Tag?

        public var space: OASIS.XLIFF.Space?

        public var language: IETF.BCP.`47`.Tag?

        public var extensions: OASIS.XLIFF.Extensions

        public var files: [OASIS.XLIFF.File]

        public var prologue: [W3C.XML.Content]

        public var epilogue: [W3C.XML.Content]

        public init(
            version: OASIS.XLIFF.Version = .v2_1,
            sourceLanguage: IETF.BCP.`47`.Tag,
            targetLanguage: IETF.BCP.`47`.Tag? = nil,
            space: OASIS.XLIFF.Space? = nil,
            language: IETF.BCP.`47`.Tag? = nil,
            extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions(),
            files: [OASIS.XLIFF.File],
            prologue: [W3C.XML.Content] = [],
            epilogue: [W3C.XML.Content] = []
        ) {
            self.version = version
            self.sourceLanguage = sourceLanguage
            self.targetLanguage = targetLanguage
            self.space = space
            self.language = language
            self.extensions = extensions
            self.files = files
            self.prologue = prologue
            self.epilogue = epilogue
        }
    }
}

extension OASIS.XLIFF.Document {

    public init(
        source: IETF.BCP.`47`.Tag,
        target: IETF.BCP.`47`.Tag,
        file: OASIS.XLIFF.Identifier = "f1",
        units: [OASIS.XLIFF.Unit]
    ) throws(OASIS.XLIFF.Error) {
        self.init(
            sourceLanguage: source,
            targetLanguage: target,
            files: [OASIS.XLIFF.File(id: file, nodes: units.map(OASIS.XLIFF.Node.unit))]
        )
        try validate()
    }
}

extension OASIS.XLIFF.Document {

    public var units: [OASIS.XLIFF.Unit] {
        files.flatMap(\.units)
    }

    public var targets: [OASIS.XLIFF.Identifier: String] {
        var result: [OASIS.XLIFF.Identifier: String] = [:]
        var seen: Set<OASIS.XLIFF.Identifier> = []
        for unit in units where seen.insert(unit.id).inserted {
            if let text = unit.targetText {
                result[unit.id] = text
            }
        }
        return result
    }

    public func target(of unit: OASIS.XLIFF.Identifier) -> String? {
        units.first { $0.id == unit }?.targetText
    }
}
