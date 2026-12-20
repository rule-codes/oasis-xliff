public import IETF_BCP_47

extension OASIS.XLIFF {

    @frozen public struct Unit: Sendable, Hashable {

        public var id: OASIS.XLIFF.Identifier

        public var name: String?

        public var canResegment: Bool?

        public var translate: Bool?

        public var sourceDirection: OASIS.XLIFF.Direction?

        public var targetDirection: OASIS.XLIFF.Direction?

        public var space: OASIS.XLIFF.Space?

        public var language: IETF.BCP.`47`.Tag?

        public var type: String?

        public var extensions: OASIS.XLIFF.Extensions

        public var notes: [OASIS.XLIFF.Note]

        public var originalData: [OASIS.XLIFF.Data]

        public var parts: [Part]

        public init(
            id: OASIS.XLIFF.Identifier,
            name: String? = nil,
            canResegment: Bool? = nil,
            translate: Bool? = nil,
            sourceDirection: OASIS.XLIFF.Direction? = nil,
            targetDirection: OASIS.XLIFF.Direction? = nil,
            space: OASIS.XLIFF.Space? = nil,
            language: IETF.BCP.`47`.Tag? = nil,
            type: String? = nil,
            extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions(),
            notes: [OASIS.XLIFF.Note] = [],
            originalData: [OASIS.XLIFF.Data] = [],
            parts: [Part]
        ) {
            self.id = id
            self.name = name
            self.canResegment = canResegment
            self.translate = translate
            self.sourceDirection = sourceDirection
            self.targetDirection = targetDirection
            self.space = space
            self.language = language
            self.type = type
            self.extensions = extensions
            self.notes = notes
            self.originalData = originalData
            self.parts = parts
        }

        public init(id: OASIS.XLIFF.Identifier, source: String, target: String? = nil, notes: [OASIS.XLIFF.Note] = []) {
            self.init(
                id: id,
                notes: notes,
                parts: [.segment(OASIS.XLIFF.Segment(source: OASIS.XLIFF.Source(source), target: target.map { OASIS.XLIFF.Target($0) }))]
            )
        }
    }
}

extension OASIS.XLIFF.Unit {

    public var sourceText: String {
        parts.map(\.source.text).joined()
    }

    public var targetText: String? {
        var result = ""
        var last: [Int: Int] = [:]
        for index in parts.indices {
            last[targetPosition(of: index)] = index
        }
        for position in parts.indices {
            guard let index = last[position] else {
                return nil
            }
            switch parts[index] {
            case .segment(let segment):
                guard let target = segment.target else { return nil }
                result += target.text

            case .ignorable(let ignorable):
                result += ignorable.target?.text ?? ignorable.source.text
            }
        }
        return result
    }

    func targetPosition(of index: Int) -> Int {
        parts[index].target?.order.map { Int(exactly: $0).map { $0 - 1 } ?? -1 } ?? index
    }
}
