import IETF_BCP_47
import IETF_RFC_3987
import W3C_XML

extension OASIS.XLIFF.Reader {

    struct Attributes {

        let element: String

        var core: [String: String]

        var xml: [String: String]

        var foreign: [W3C.XML.Attribute]

        init(_ element: W3C.XML.Element, scope: OASIS.XLIFF.Scope) throws(OASIS.XLIFF.Error) {
            self.element = element.name.local
            self.core = [:]
            self.xml = [:]
            self.foreign = []
            for attribute in element.attributes {
                switch try scope.attribute(attribute.name) {
                case nil:
                    core[attribute.name.local] = attribute.value

                case OASIS.XLIFF.Namespace.xml:
                    xml[attribute.name.local] = attribute.value

                case OASIS.XLIFF.Namespace.core:
                    throw .unexpectedAttribute(attribute.name.qualified, on: self.element)

                default:
                    foreign.append(attribute)
                }
            }
        }
    }
}

extension OASIS.XLIFF.Reader.Attributes {

    mutating func string(_ name: String) -> String? {
        core.removeValue(forKey: name)
    }

    mutating func required(_ name: String) throws(OASIS.XLIFF.Error) -> String {
        guard let value = string(name) else {
            throw .missingAttribute(name, on: element)
        }
        return value
    }

    mutating func identifier(_ name: String) -> OASIS.XLIFF.Identifier? {
        string(name).map { OASIS.XLIFF.Identifier($0) }
    }

    mutating func identifiers(_ name: String) -> [OASIS.XLIFF.Identifier]? {
        string(name).map { value in
            value.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\n" || $0 == "\r" })
                .map { OASIS.XLIFF.Identifier(String($0)) }
        }
    }

    mutating func boolean(_ name: String) throws(OASIS.XLIFF.Error) -> Bool? {
        guard let value = string(name) else { return nil }
        switch value {
        case "yes": return true
        case "no": return false
        default: throw .invalidValue(value, attribute: name, on: element)
        }
    }

    mutating func value<Value: RawRepresentable>(
        _ name: String,
        as type: Value.Type
    ) throws(OASIS.XLIFF.Error) -> Value? where Value.RawValue == String {
        guard let value = string(name) else { return nil }
        guard let result = Value(rawValue: value) else {
            throw .invalidValue(value, attribute: name, on: element)
        }
        return result
    }

    mutating func reference(_ name: String) throws(OASIS.XLIFF.Error) -> IETF.RFC.`3987`.IRI.Reference? {
        guard let value = string(name) else { return nil }
        do {
            return try IETF.RFC.`3987`.IRI.Reference(value)
        } catch {
            throw .invalidValue(value, attribute: name, on: element)
        }
    }

    mutating func integer(_ name: String) throws(OASIS.XLIFF.Error) -> UInt? {
        guard let value = string(name) else { return nil }
        guard !value.isEmpty, value.utf8.allSatisfy({ (0x30...0x39).contains($0) }), let result = UInt(value)
        else {
            throw .invalidValue(value, attribute: name, on: element)
        }
        return result
    }

    mutating func language(_ value: String?, attribute name: String) throws(OASIS.XLIFF.Error) -> IETF.BCP.`47`.Tag? {
        guard let value else { return nil }
        do {
            return try IETF.BCP.`47`.Tag(value)
        } catch {
            throw .invalidValue(value, attribute: name, on: element)
        }
    }

    mutating func space() throws(OASIS.XLIFF.Error) -> OASIS.XLIFF.Space? {
        guard let value = xml.removeValue(forKey: "space") else { return nil }
        guard let space = OASIS.XLIFF.Space(rawValue: value) else {
            throw .invalidValue(value, attribute: "xml:space", on: element)
        }
        return space
    }

    mutating func xmlLanguage() throws(OASIS.XLIFF.Error) -> IETF.BCP.`47`.Tag? {
        try language(xml.removeValue(forKey: "lang"), attribute: "xml:lang")
    }

    func finish() throws(OASIS.XLIFF.Error) {
        if let name = core.keys.sorted().first {
            throw .unexpectedAttribute(name, on: element)
        }
        if let name = xml.keys.sorted().first {
            throw .unexpectedAttribute("xml:" + name, on: element)
        }
        if let attribute = foreign.first {
            throw .unexpectedAttribute(attribute.name.qualified, on: element)
        }
    }

    func extensions(_ namespaces: [W3C.XML.Namespace]) throws(OASIS.XLIFF.Error) -> OASIS.XLIFF.Extensions {
        if let name = core.keys.sorted().first {
            throw .unexpectedAttribute(name, on: element)
        }
        var attributes: [W3C.XML.Attribute] = xml.sorted { $0.key < $1.key }.map { key, value in
            W3C.XML.Attribute(name: W3C.XML.Name(local: key, prefix: "xml"), value: value)
        }
        attributes += foreign
        return OASIS.XLIFF.Extensions(namespaces: namespaces, attributes: attributes)
    }
}
