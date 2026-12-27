extension OASIS.XLIFF.Validator {

    static func events(_ content: [OASIS.XLIFF.Inline]) -> [Event] {
        var result: [Event] = []
        for item in content {
            switch item {
            case .standalone(let code):
                result.append(Event(key: "ph " + code.id.value, id: code.id, reorder: code.canReorder ?? .yes))

            case .spanning(let code):
                let reorder = code.canReorder ?? .yes
                result.append(Event(key: "pc " + code.id.value, id: code.id, reorder: reorder))
                result += events(code.content)
                result.append(
                    Event(key: "/pc " + code.id.value, id: code.id, reorder: reorder == .firstNo ? .no : reorder)
                )

            case .start(let code):
                result.append(Event(key: "sc " + code.id.value, id: code.id, reorder: code.canReorder ?? .yes))

            case .end(let code):
                if let id = code.startReference ?? code.id {
                    result.append(Event(key: "ec " + id.value, id: id, reorder: code.canReorder ?? .yes))
                }

            case .annotation(let annotation):
                result += events(annotation.content)

            default:
                break
            }
        }
        return result
    }

    static func sequences(_ events: [Event]) -> [[Event]] {
        var result: [[Event]] = []
        var current: [Event] = []
        for event in events {
            switch event.reorder {
            case .firstNo:
                if current.count > 1 { result.append(current) }
                current = [event]

            case .no:
                current.append(event)

            case .yes:
                if current.count > 1 { result.append(current) }
                current = []
            }
        }
        if current.count > 1 { result.append(current) }
        return result
    }

    static func holds(_ run: [String], in keys: [String]) -> Bool {
        var rest = keys[...]
        while !rest.isEmpty {
            if rest.starts(with: run) { return true }
            rest = rest.dropFirst()
        }
        return false
    }

    func hints(_ unit: OASIS.XLIFF.Unit) throws(OASIS.XLIFF.Error) {
        for side in [unit.parts.map({ $0.source.content }), unit.parts.compactMap({ $0.target?.content })] {
            var previous: OASIS.XLIFF.Code.Reorder?
            for event in Self.events(side.flatMap { $0 }) {
                if event.reorder == .no, previous == nil || previous == .yes {
                    throw .nonReorderableSequence(event.id)
                }
                previous = event.reorder
            }
        }
        for part in unit.parts {
            guard let target = part.target else { continue }
            let keys = Self.events(target.content).map({ $0.key })
            for sequence in Self.sequences(Self.events(part.source.content)) {
                let expected = sequence.map({ $0.key })
                if let first = sequence.first, !Self.holds(expected, in: keys) {
                    throw .nonReorderableSequence(first.id)
                }
            }
            let present = Set(Self.flattened(target.content).compactMap(Self.removal))
            for item in Self.flattened(part.source.content) {
                guard Self.canDelete(item) == false, let key = Self.removal(item) else { continue }
                guard present.contains(key) else { throw .missingNonRemovableCode(key.id) }
            }
        }
    }

    static func removal(_ item: OASIS.XLIFF.Inline) -> Removal? {
        switch item {
        case .standalone(let code): Removal(element: "ph", id: code.id)
        case .spanning(let code): Removal(element: "pc", id: code.id)
        case .start(let code): Removal(element: "sc", id: code.id)
        case .end(let code): (code.startReference ?? code.id).map { Removal(element: "ec", id: $0) }
        default: nil
        }
    }

    static func canDelete(_ item: OASIS.XLIFF.Inline) -> Bool? {
        switch item {
        case .standalone(let code): code.canDelete
        case .spanning(let code): code.canDelete
        case .start(let code): code.canDelete
        case .end(let code): code.canDelete
        default: nil
        }
    }
}
