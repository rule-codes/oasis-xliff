import W3C_XML

extension OASIS.XLIFF.Document {

    public var bytes: [UInt8] {
        OASIS.XLIFF.Writer().document(self).encode(options: W3C.XML.Options(includeDeclaration: true))
    }
}
