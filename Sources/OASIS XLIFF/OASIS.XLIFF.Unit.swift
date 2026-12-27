public import IETF_BCP_47
import Product_Macro

extension OASIS.XLIFF {

    @Memberwise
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

        public var extensions: OASIS.XLIFF.Extensions = OASIS.XLIFF.Extensions()

        public var notes: [OASIS.XLIFF.Note] = []

        public var originalData: [OASIS.XLIFF.Data] = []

        public var parts: [Part]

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
        parts.map({ $0.source.text }).joined()
    }

    public var targetText: String? {
        var result = ""
        var last: [Int: Int] = [:]
        for index in parts.indices {
            last[parts[index].targetPosition(at: index)] = index
        }
        for position in parts.indices {
            guard let index = last[position], parts.indices.contains(index) else {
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
}

extension OASIS.XLIFF.Unit.Part {

    func targetPosition(at index: Int) -> Int {
        target?.order.map { Int(bitPattern: $0 &- 1) } ?? index
    }
}
