import W3C_XML

extension OASIS.XLIFF {

    struct Scope: Sendable {

        var bindings: [String: IETF.RFC.`3987`.IRI.Reference]

        var defaultNamespace: IETF.RFC.`3987`.IRI.Reference?

        init(bindings: [String: IETF.RFC.`3987`.IRI.Reference] = ["xml": OASIS.XLIFF.Namespace.xml], defaultNamespace: IETF.RFC.`3987`.IRI.Reference? = nil) {
            self.bindings = bindings
            self.defaultNamespace = defaultNamespace
        }
    }
}

extension OASIS.XLIFF.Scope {

    func adding(_ namespaces: [W3C.XML.Namespace]) -> Self {
        var copy = self
        for namespace in namespaces {
            if let prefix = namespace.prefix {
                copy.bindings[prefix] = namespace.uri
            } else {
                copy.defaultNamespace = namespace.uri
            }
        }
        return copy
    }

    func element(_ name: W3C.XML.Name) throws(OASIS.XLIFF.Error) -> IETF.RFC.`3987`.IRI.Reference? {
        guard let prefix = name.prefix else { return defaultNamespace }
        guard let uri = bindings[prefix] else { throw .undeclaredPrefix(prefix) }
        return uri
    }

    func attribute(_ name: W3C.XML.Name) throws(OASIS.XLIFF.Error) -> IETF.RFC.`3987`.IRI.Reference? {
        guard let prefix = name.prefix else { return nil }
        guard let uri = bindings[prefix] else { throw .undeclaredPrefix(prefix) }
        return uri
    }

    func isCore(_ element: W3C.XML.Element) throws(OASIS.XLIFF.Error) -> Bool {
        try self.element(element.name) == OASIS.XLIFF.Namespace.core
    }

    func selfContained(_ element: W3C.XML.Element) -> W3C.XML.Element {
        var used: Set<String> = []
        var usesDefault = false
        collect(element, into: &used, usesDefault: &usesDefault)
        var copy = element
        let declared = Set(element.namespaces.map { $0.prefix ?? "" })
        for prefix in used.sorted() where prefix != "xml" && !declared.contains(prefix) {
            if let uri = bindings[prefix] {
                copy.namespaces.append(W3C.XML.Namespace(prefix: prefix, uri: uri))
            }
        }
        if usesDefault, !declared.contains(""), let defaultNamespace {
            copy.namespaces.insert(W3C.XML.Namespace(uri: defaultNamespace), at: 0)
        }
        return copy
    }

    private func collect(_ element: W3C.XML.Element, into used: inout Set<String>, usesDefault: inout Bool) {
        if let prefix = element.name.prefix {
            used.insert(prefix)
        } else {
            usesDefault = true
        }
        for attribute in element.attributes {
            if let prefix = attribute.name.prefix {
                used.insert(prefix)
            }
        }
        for child in element.children {
            collect(child, into: &used, usesDefault: &usesDefault)
        }
    }
}
