extension OASIS.XLIFF {

    static func scalars(of text: String, satisfy production: (Unicode.Scalar) -> Bool) -> Bool {
        text.unicodeScalars.allSatisfy(production)
    }
}
