import W3C_XML

extension OASIS.XLIFF.Writer {

    struct Attributes {

        var list: [W3C.XML.Attribute] = []
    }
}

extension OASIS.XLIFF.Writer.Attributes {

    mutating func add(_ name: String, _ value: String?) {
        if let value {
            list.append(W3C.XML.Attribute(name: W3C.XML.Name(local: name), value: value))
        }
    }

    mutating func add(xml name: String, _ value: String?) {
        if let value {
            list.append(W3C.XML.Attribute(name: W3C.XML.Name(local: name, prefix: "xml"), value: value))
        }
    }

    mutating func add(_ name: String, _ value: OASIS.XLIFF.Identifier?) {
        add(name, value?.value)
    }

    mutating func add(_ name: String, _ value: Bool?) {
        add(name, value.map { $0 ? "yes" : "no" })
    }

    mutating func add(_ name: String, _ value: [OASIS.XLIFF.Identifier]?) {
        add(name, value.map { $0.map({ $0.value }).joined(separator: " ") })
    }

    mutating func add<Value: CustomStringConvertible>(_ name: String, _ value: Value?) {
        add(name, value?.description)
    }

    mutating func add<Value: CustomStringConvertible>(xml name: String, _ value: Value?) {
        add(xml: name, value?.description)
    }
}
