import IETF_BCP_47
import W3C_XML

extension OASIS.XLIFF.Validator {

    func unit(_ unit: OASIS.XLIFF.Unit, context: Context) throws(OASIS.XLIFF.Error) {
        let scope = context.scope.adding(unit.extensions.namespaces)
        let language = unit.language ?? context.language
        try text(unit.name, in: "unit")
        try structuralType(unit.type, on: "unit")
        try attributes(unit.extensions, on: "unit", scope: scope, allowed: .any)
        try elements(unit.extensions, at: .unit, scope: scope)
        try notes(unit.notes, scope: scope)
        guard unit.parts.contains(where: { if case .segment = $0 { true } else { false } }) else {
            throw .missingElement("segment", in: "unit")
        }
        var data: Set<OASIS.XLIFF.Identifier> = []
        for item in unit.originalData {
            try identifier(item.id, on: "data")
            guard data.insert(item.id).inserted else {
                throw .duplicateIdentifier(item.id, element: "data")
            }
            if item.space == .default {
                throw .invalidValue(OASIS.XLIFF.Space.default.description, attribute: "xml:space", on: "data")
            }
            for piece in item.content {
                if case .codePoint(let point) = piece {
                    try codePoint(point)
                } else if let element = Self.element(piece) {
                    throw .unexpectedElement(element, in: "data")
                }
            }
        }
        for part in unit.parts {
            try self.part(part, unit: unit, scope: scope, language: language, context: context)
        }
        let sources = unit.parts.flatMap { Self.flattened($0.source.content) }
        let targets = unit.parts.flatMap { Self.flattened($0.target?.content ?? []) }
        try pairing(sources)
        try pairing(targets)
        try references(unit, data: data, context: context)
        try hints(unit)
        try identifiers(unit)
        try order(unit)
    }

    func part(
        _ part: OASIS.XLIFF.Unit.Part,
        unit: OASIS.XLIFF.Unit,
        scope outer: OASIS.XLIFF.Scope,
        language: IETF.BCP.`47`.Tag?,
        context: Context
    ) throws(OASIS.XLIFF.Error) {
        let element: String
        let namespaces: [W3C.XML.Namespace]
        switch part {
        case .segment(let segment):
            element = "segment"
            namespaces = segment.namespaces
            if let subState = segment.subState {
                guard segment.state != nil else { throw .subStateWithoutState }
                guard qualified(subState) != nil else {
                    throw .invalidValue(subState, attribute: "subState", on: "segment")
                }
            }
            if let state = segment.state, state != .initial, segment.target == nil {
                throw .stateWithoutTarget(state)
            }

        case .ignorable(let ignorable):
            element = "ignorable"
            namespaces = ignorable.namespaces
        }
        if let id = part.id {
            try identifier(id, on: element)
        }
        let scope = outer.adding(namespaces)
        let source = part.source
        let sourceLanguage = source.language ?? language ?? document.sourceLanguage
        guard matches(sourceLanguage, document.sourceLanguage) else {
            throw .languageMismatch(
                element: "source",
                expected: document.sourceLanguage.value,
                found: sourceLanguage.value
            )
        }
        try inline(source.content, scope: scope.adding(source.namespaces), unit: unit, context: context)
        if let target = part.target {
            guard let expected = document.targetLanguage else { throw .missingTargetLanguage }
            let targetLanguage = target.language ?? language ?? expected
            guard matches(targetLanguage, expected) else {
                throw .languageMismatch(element: "target", expected: expected.value, found: targetLanguage.value)
            }
            try inline(target.content, scope: scope.adding(target.namespaces), unit: unit, context: context)
        }
    }

    func codePoint(_ point: OASIS.XLIFF.CodePoint) throws(OASIS.XLIFF.Error) {
        guard point.isEncodable else {
            throw .invalidValue(point.hex, attribute: "hex", on: "cp")
        }
    }
}

extension OASIS.XLIFF.Validator {

    static func element(_ inline: OASIS.XLIFF.Inline) -> String? {
        switch inline {
        case .text: nil
        case .codePoint: "cp"
        case .standalone: "ph"
        case .spanning: "pc"
        case .start: "sc"
        case .end: "ec"
        case .annotation: "mrk"
        case .annotationStart: "sm"
        case .annotationEnd: "em"
        }
    }

    static func identity(_ inline: OASIS.XLIFF.Inline) -> (id: OASIS.XLIFF.Identifier, element: String)? {
        let id: OASIS.XLIFF.Identifier? =
            switch inline {
            case .standalone(let code): code.id
            case .spanning(let code): code.id
            case .start(let code): code.id
            case .end(let code): code.id
            case .annotation(let annotation): annotation.id
            case .annotationStart(let annotation): annotation.id
            case .text, .codePoint, .annotationEnd: nil
            }
        guard let id, let element = element(inline) else { return nil }
        return (id, element)
    }

    static func flattened(_ content: [OASIS.XLIFF.Inline]) -> [OASIS.XLIFF.Inline] {
        var result: [OASIS.XLIFF.Inline] = []
        for item in content {
            result.append(item)
            switch item {
            case .spanning(let code): result += flattened(code.content)
            case .annotation(let annotation): result += flattened(annotation.content)
            default: break
            }
        }
        return result
    }
}
