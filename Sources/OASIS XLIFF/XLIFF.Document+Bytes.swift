import W3C_XML

extension OASIS.XLIFF.Document {

    public var bytes: [UInt8] {
        get throws(W3C.XML.Encode.Error) {
            try OASIS.XLIFF.Writer().document(self).encode(options: W3C.XML.Options(includeDeclaration: true))
        }
    }
}
