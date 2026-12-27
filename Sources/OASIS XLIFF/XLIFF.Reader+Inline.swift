import W3C_XML

extension OASIS.XLIFF.Reader {

    func inline(
        _ element: W3C.XML.Element,
        scope: OASIS.XLIFF.Scope,
        codes: Bool
    ) throws(OASIS.XLIFF.Error) -> [OASIS.XLIFF.Inline] {
        var result: [OASIS.XLIFF.Inline] = []
        for item in element.content {
            switch item {
            case .text(let text), .cdata(let text):
                if case .text(let previous) = result.last {
                    _ = result.popLast()
                    result.append(.text(previous + text))
                } else {
                    result.append(.text(text))
                }

            case .comment, .instruction:
                break

            case .element(let child):
                let childScope = scope.adding(child.namespaces)
                guard try childScope.isCore(child) else {
                    throw .unexpectedElement(child.name.qualified, in: element.name.local)
                }
                if child.name.local == "cp" {
                    result.append(.codePoint(try codePoint(child, scope: childScope)))
                } else if codes {
                    result.append(try code(child, scope: childScope, in: element.name.local))
                } else {
                    throw .unexpectedElement(child.name.qualified, in: element.name.local)
                }
            }
        }
        return result
    }

    func codePoint(_ element: W3C.XML.Element, scope: OASIS.XLIFF.Scope) throws(OASIS.XLIFF.Error) -> OASIS.XLIFF.CodePoint {
        var attributes = try Attributes(element, scope: scope)
        let hex = try attributes.required("hex")
        try attributes.finish()
        try empty(element)
        guard let point = OASIS.XLIFF.CodePoint(hex: hex) else {
            throw .invalidValue(hex, attribute: "hex", on: "cp")
        }
        return point
    }

    func empty(_ element: W3C.XML.Element) throws(OASIS.XLIFF.Error) {
        for item in element.content {
            switch item {
            case .element(let child):
                throw .unexpectedElement(child.name.qualified, in: element.name.local)

            case .text(let text), .cdata(let text):
                guard text.isEmpty else { throw .unexpectedText(in: element.name.local) }

            case .comment, .instruction:
                break
            }
        }
    }

    func code(_ element: W3C.XML.Element, scope: OASIS.XLIFF.Scope, in parent: String) throws(OASIS.XLIFF.Error) -> OASIS.XLIFF.Inline {
        var attributes = try Attributes(element, scope: scope)
        let declarations = Self.declarations(element)
        switch element.name.local {
        case "ph":
            try empty(element)
            return .standalone(
                OASIS.XLIFF.Code.Standalone(
                    id: try OASIS.XLIFF.Identifier(attributes.required("id")),
                    canCopy: try attributes.boolean("canCopy"),
                    canDelete: try attributes.boolean("canDelete"),
                    canReorder: try attributes.value("canReorder", as: OASIS.XLIFF.Code.Reorder.self),
                    copyOf: attributes.identifier("copyOf"),
                    display: attributes.string("disp"),
                    equivalent: attributes.string("equiv"),
                    data: attributes.identifier("dataRef"),
                    subFlows: attributes.identifiers("subFlows"),
                    type: try attributes.value("type", as: OASIS.XLIFF.Code.Kind.self),
                    subType: attributes.string("subType"),
                    extensions: try attributes.extensions(declarations)
                )
            )

        case "pc":
            return .spanning(
                OASIS.XLIFF.Code.Spanning(
                    id: try OASIS.XLIFF.Identifier(attributes.required("id")),
                    canCopy: try attributes.boolean("canCopy"),
                    canDelete: try attributes.boolean("canDelete"),
                    canOverlap: try attributes.boolean("canOverlap"),
                    canReorder: try attributes.value("canReorder", as: OASIS.XLIFF.Code.Reorder.self),
                    copyOf: attributes.identifier("copyOf"),
                    displayStart: attributes.string("dispStart"),
                    displayEnd: attributes.string("dispEnd"),
                    equivalentStart: attributes.string("equivStart"),
                    equivalentEnd: attributes.string("equivEnd"),
                    dataStart: attributes.identifier("dataRefStart"),
                    dataEnd: attributes.identifier("dataRefEnd"),
                    subFlowsStart: attributes.identifiers("subFlowsStart"),
                    subFlowsEnd: attributes.identifiers("subFlowsEnd"),
                    type: try attributes.value("type", as: OASIS.XLIFF.Code.Kind.self),
                    subType: attributes.string("subType"),
                    direction: try attributes.value("dir", as: OASIS.XLIFF.Direction.self),
                    extensions: try attributes.extensions(declarations),
                    content: try inline(element, scope: scope, codes: true)
                )
            )

        case "sc":
            try empty(element)
            return .start(
                OASIS.XLIFF.Code.Start(
                    id: try OASIS.XLIFF.Identifier(attributes.required("id")),
                    isolated: try attributes.boolean("isolated"),
                    canCopy: try attributes.boolean("canCopy"),
                    canDelete: try attributes.boolean("canDelete"),
                    canOverlap: try attributes.boolean("canOverlap"),
                    canReorder: try attributes.value("canReorder", as: OASIS.XLIFF.Code.Reorder.self),
                    copyOf: attributes.identifier("copyOf"),
                    display: attributes.string("disp"),
                    equivalent: attributes.string("equiv"),
                    data: attributes.identifier("dataRef"),
                    subFlows: attributes.identifiers("subFlows"),
                    type: try attributes.value("type", as: OASIS.XLIFF.Code.Kind.self),
                    subType: attributes.string("subType"),
                    direction: try attributes.value("dir", as: OASIS.XLIFF.Direction.self),
                    extensions: try attributes.extensions(declarations)
                )
            )

        case "ec":
            try empty(element)
            return .end(
                OASIS.XLIFF.Code.End(
                    id: attributes.identifier("id"),
                    startReference: attributes.identifier("startRef"),
                    isolated: try attributes.boolean("isolated"),
                    canCopy: try attributes.boolean("canCopy"),
                    canDelete: try attributes.boolean("canDelete"),
                    canOverlap: try attributes.boolean("canOverlap"),
                    canReorder: try attributes.value("canReorder", as: OASIS.XLIFF.Code.Reorder.self),
                    copyOf: attributes.identifier("copyOf"),
                    display: attributes.string("disp"),
                    equivalent: attributes.string("equiv"),
                    data: attributes.identifier("dataRef"),
                    subFlows: attributes.identifiers("subFlows"),
                    type: try attributes.value("type", as: OASIS.XLIFF.Code.Kind.self),
                    subType: attributes.string("subType"),
                    direction: try attributes.value("dir", as: OASIS.XLIFF.Direction.self),
                    extensions: try attributes.extensions(declarations)
                )
            )

        case "mrk":
            return .annotation(
                OASIS.XLIFF.Annotation(
                    id: try OASIS.XLIFF.Identifier(attributes.required("id")),
                    translate: try attributes.boolean("translate"),
                    type: attributes.string("type").map(OASIS.XLIFF.Annotation.Kind.init(rawValue:)),
                    reference: attributes.string("ref"),
                    value: attributes.string("value"),
                    extensions: try attributes.extensions(declarations),
                    content: try inline(element, scope: scope, codes: true)
                )
            )

        case "sm":
            try empty(element)
            return .annotationStart(
                OASIS.XLIFF.Annotation.Start(
                    id: try OASIS.XLIFF.Identifier(attributes.required("id")),
                    translate: try attributes.boolean("translate"),
                    type: attributes.string("type").map(OASIS.XLIFF.Annotation.Kind.init(rawValue:)),
                    reference: attributes.string("ref"),
                    value: attributes.string("value"),
                    extensions: try attributes.extensions(declarations)
                )
            )

        case "em":
            try empty(element)
            let reference = try OASIS.XLIFF.Identifier(attributes.required("startRef"))
            try attributes.finish()
            return .annotationEnd(OASIS.XLIFF.Annotation.End(startReference: reference))

        default:
            throw .unexpectedElement(element.name.qualified, in: parent)
        }
    }
}
