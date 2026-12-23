import W3C_XML

extension OASIS.XLIFF.Document {

    public init<Bytes: Swift::Collection<UInt8> & Sendable>(
        parsing bytes: Bytes,
        prefixes: [String: String] = [:]
    ) throws(OASIS.XLIFF.Error) {
        let xml: W3C.XML.Document
        do throws(W3C.XML.Parse.Error) {
            xml = try W3C.XML.Document(bytes)
        } catch {
            throw .xml(error)
        }
        self = try OASIS.XLIFF.Reader().document(xml)
        try validate(prefixes: prefixes)
    }
}
