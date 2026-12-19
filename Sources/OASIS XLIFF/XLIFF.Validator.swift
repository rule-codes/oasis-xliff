import IETF_BCP_47
import W3C_XML

extension OASIS.XLIFF.Document {

    public func validate(prefixes: [String: String] = [:]) throws(OASIS.XLIFF.Error) {
        try OASIS.XLIFF.Validator(document: self, prefixes: prefixes).validate()
    }
}

extension OASIS.XLIFF {

    struct Validator {

        let document: OASIS.XLIFF.Document

        let prefixes: [String: String]
    }
}

extension OASIS.XLIFF.Validator {

    func validate() throws(OASIS.XLIFF.Error) {
        guard !document.files.isEmpty else { throw .missingElement("file", in: "xliff") }
        let scope = OASIS.XLIFF.Scope().adding(document.extensions.namespaces)
        if let element = document.extensions.elements.first {
            throw .unexpectedElement(element.name.qualified, in: "xliff")
        }
        try attributes(document.extensions, on: "xliff", scope: scope, allowed: .any)
        let hasTarget = document.units.contains { unit in unit.parts.contains { $0.target != nil } }
        if hasTarget, document.targetLanguage == nil {
            throw .missingTargetLanguage
        }
        var files: Set<OASIS.XLIFF.Identifier> = []
        for file in document.files {
            try identifier(file.id, on: "file")
            guard files.insert(file.id).inserted else {
                throw .duplicateIdentifier(file.id, element: "file")
            }
            try self.file(file, scope: scope)
        }
    }

    func file(_ file: OASIS.XLIFF.File, scope outer: OASIS.XLIFF.Scope) throws(OASIS.XLIFF.Error) {
        let scope = outer.adding(file.extensions.namespaces)
        guard !file.nodes.isEmpty else { throw .missingElement("unit", in: "file") }
        if let skeleton = file.skeleton {
            guard (skeleton.href == nil) != skeleton.content.isEmpty else { throw .invalidSkeleton }
            for item in skeleton.content {
                if case .element(let element) = item,
                    try scope.adding(skeleton.namespaces).adding(element.namespaces).isCore(element)
                {
                    throw .unexpectedElement(element.name.qualified, in: "skeleton")
                }
            }
        }
        try attributes(file.extensions, on: "file", scope: scope, allowed: .any)
        try elements(file.extensions, at: .file, scope: scope)
        try notes(file.notes, scope: scope)
        var groups: Set<OASIS.XLIFF.Identifier> = []
        var units: Set<OASIS.XLIFF.Identifier> = []
        try collect(file.nodes, groups: &groups, units: &units)
        let context = Context(
            scope: scope,
            language: file.language ?? document.language,
            file: file.id,
            groups: [],
            units: units
        )
        for node in file.nodes {
            try self.node(node, context: context)
        }
    }

    func collect(
        _ nodes: [OASIS.XLIFF.Node],
        groups: inout Set<OASIS.XLIFF.Identifier>,
        units: inout Set<OASIS.XLIFF.Identifier>
    ) throws(OASIS.XLIFF.Error) {
        for node in nodes {
            switch node {
            case .unit(let unit):
                try identifier(unit.id, on: "unit")
                guard units.insert(unit.id).inserted else {
                    throw .duplicateIdentifier(unit.id, element: "unit")
                }

            case .group(let group):
                try identifier(group.id, on: "group")
                guard groups.insert(group.id).inserted else {
                    throw .duplicateIdentifier(group.id, element: "group")
                }
                try collect(group.nodes, groups: &groups, units: &units)
            }
        }
    }

    func node(_ node: OASIS.XLIFF.Node, context: Context) throws(OASIS.XLIFF.Error) {
        switch node {
        case .unit(let unit):
            try self.unit(unit, context: context)

        case .group(let group):
            var inner = context
            inner.scope = context.scope.adding(group.extensions.namespaces)
            inner.language = group.language ?? context.language
            inner.groups.append(group.id)
            try text(group.name, in: "group")
            try structuralType(group.type, on: "group")
            try attributes(group.extensions, on: "group", scope: inner.scope, allowed: .any)
            try elements(group.extensions, at: .group, scope: inner.scope)
            try notes(group.notes, scope: inner.scope)
            for child in group.nodes {
                try self.node(child, context: inner)
            }
        }
    }
}

extension OASIS.XLIFF.Validator {

    func identifier(_ id: OASIS.XLIFF.Identifier, on element: String) throws(OASIS.XLIFF.Error) {
        guard id.isToken else { throw .invalidValue(id.value, attribute: "id", on: element) }
    }

    func text(_ value: String?, in element: String) throws(OASIS.XLIFF.Error) {
        guard let value else { return }
        guard OASIS.XLIFF.scalars(of: value, satisfy: W3C.XML.isChar) else {
            throw .invalidCharacter(in: element)
        }
    }

    func qualified(_ value: String) -> (prefix: Substring, value: Substring)? {
        guard let colon = value.firstIndex(of: ":") else { return nil }
        let prefix = value[..<colon]
        let rest = value[value.index(after: colon)...]
        guard !prefix.isEmpty, !rest.isEmpty,
            !prefix.utf8.contains(where: OASIS.XLIFF.isWhitespace),
            !rest.utf8.contains(where: OASIS.XLIFF.isWhitespace)
        else { return nil }
        return (prefix, rest)
    }

    func structuralType(_ type: String?, on element: String) throws(OASIS.XLIFF.Error) {
        guard let type else { return }
        guard let parts = qualified(type), parts.prefix != "xlf" else {
            throw .invalidValue(type, attribute: "type", on: element)
        }
    }

    func attributes(
        _ extensions: OASIS.XLIFF.Extensions,
        on element: String,
        scope outer: OASIS.XLIFF.Scope,
        allowed: Allowed
    ) throws(OASIS.XLIFF.Error) {
        let scope = outer.adding(extensions.namespaces)
        for attribute in extensions.attributes {
            try text(attribute.value, in: element)
            let namespace = try scope.attribute(attribute.name)
            let permitted: Bool
            switch (allowed, namespace) {
            case (_, nil), (_, OASIS.XLIFF.Namespace.core?):
                permitted = false

            case (.any, _):
                permitted = true

            case (.annotation, let uri?):
                permitted = uri != OASIS.XLIFF.Namespace.xml

            case (.code, let uri?):
                permitted = OASIS.XLIFF.Namespace.codeAttributes.contains(uri)

            case (.none, _):
                permitted = false
            }
            guard permitted else {
                throw .unexpectedAttribute(attribute.name.qualified, on: element)
            }
        }
    }

    func elements(
        _ extensions: OASIS.XLIFF.Extensions,
        at point: OASIS.XLIFF.Namespace.Point,
        scope: OASIS.XLIFF.Scope
    ) throws(OASIS.XLIFF.Error) {
        let modules = OASIS.XLIFF.Namespace.moduleElements(at: point)
        let name =
            switch point {
            case .file: "file"
            case .group: "group"
            case .unit: "unit"
            }
        var counts: [String: Int] = [:]
        var identifiers: Set<String> = []
        for element in extensions.elements {
            let elementScope = scope.adding(element.namespaces)
            guard let namespace = try elementScope.element(element.name), namespace != OASIS.XLIFF.Namespace.core else {
                throw .unexpectedElement(element.name.qualified, in: name)
            }
            if let allowed = modules[namespace] {
                guard let limit = allowed[element.name.local] else {
                    throw .unexpectedElement(element.name.qualified, in: name)
                }
                let key = namespace.value + " " + element.name.local
                counts[key, default: 0] += 1
                if let limit, let count = counts[key], count > limit {
                    throw .unexpectedElement(element.name.qualified, in: name)
                }
            } else {
                try extensionIdentifiers(element, into: &identifiers)
            }
        }
    }

    func extensionIdentifiers(_ element: W3C.XML.Element, into identifiers: inout Set<String>) throws(OASIS.XLIFF.Error) {
        for attribute in element.attributes
        where (attribute.name.prefix == nil && attribute.name.local == "id")
            || (attribute.name.prefix == "xml" && attribute.name.local == "id")
        {
            guard identifiers.insert(attribute.value).inserted else {
                throw .duplicateIdentifier(OASIS.XLIFF.Identifier(attribute.value), element: element.name.qualified)
            }
        }
        for child in element.children {
            try extensionIdentifiers(child, into: &identifiers)
        }
    }

    func notes(_ notes: [OASIS.XLIFF.Note], scope: OASIS.XLIFF.Scope) throws(OASIS.XLIFF.Error) {
        var identifiers: Set<OASIS.XLIFF.Identifier> = []
        for note in notes {
            try text(note.text, in: "note")
            try text(note.category, in: "note")
            if let id = note.id {
                try identifier(id, on: "note")
                guard identifiers.insert(id).inserted else {
                    throw .duplicateIdentifier(id, element: "note")
                }
            }
            if let priority = note.priority, !(1...10).contains(priority) {
                throw .invalidValue(String(priority), attribute: "priority", on: "note")
            }
            try attributes(note.extensions, on: "note", scope: scope, allowed: .any)
            if let element = note.extensions.elements.first {
                throw .unexpectedElement(element.name.qualified, in: "note")
            }
        }
    }

    func matches(_ lhs: IETF.BCP.`47`.Tag, _ rhs: IETF.BCP.`47`.Tag) -> Bool {
        lhs.value.lowercased() == rhs.value.lowercased()
    }
}
