extension OASIS.XLIFF {

    @frozen public enum Inline: Sendable, Hashable {

        case text(String)

        case codePoint(OASIS.XLIFF.CodePoint)

        indirect case standalone(OASIS.XLIFF.Code.Standalone)

        indirect case spanning(OASIS.XLIFF.Code.Spanning)

        indirect case start(OASIS.XLIFF.Code.Start)

        indirect case end(OASIS.XLIFF.Code.End)

        indirect case annotation(OASIS.XLIFF.Annotation)

        indirect case annotationStart(OASIS.XLIFF.Annotation.Start)

        indirect case annotationEnd(OASIS.XLIFF.Annotation.End)
    }
}

extension OASIS.XLIFF.Inline {

    public static func content(_ text: String) -> [OASIS.XLIFF.Inline] {
        content(text, keeping: W3C.XML.isChar)
    }

    static func content(_ text: String, keeping production: (Unicode.Scalar) -> Bool) -> [OASIS.XLIFF.Inline] {
        let scalars = text.unicodeScalars
        var result: [OASIS.XLIFF.Inline] = []
        var runStart = scalars.startIndex
        var index = scalars.startIndex
        while index < scalars.endIndex {
            let scalar = scalars[index]
            let next = scalars.index(after: index)
            if !production(scalar) {
                if runStart < index {
                    result.append(.text(String(scalars[runStart..<index])))
                }
                result.append(.codePoint(OASIS.XLIFF.CodePoint(scalar.value)))
                runStart = next
            }
            index = next
        }
        if runStart == scalars.startIndex, !text.isEmpty {
            result.append(.text(text))
        } else if runStart < scalars.endIndex {
            result.append(.text(String(scalars[runStart...])))
        }
        return result
    }
}

extension [OASIS.XLIFF.Inline] {

    var plainText: String {
        var result = ""
        for item in self {
            switch item {
            case .text(let text):
                result += text

            case .codePoint(let point):
                result.unicodeScalars.append(point.scalar ?? "\u{FFFD}")

            case .standalone(let code):
                result += code.equivalent ?? ""

            case .spanning(let code):
                result += code.equivalentStart ?? ""
                result += code.content.plainText
                result += code.equivalentEnd ?? ""

            case .start(let code):
                result += code.equivalent ?? ""

            case .end(let code):
                result += code.equivalent ?? ""

            case .annotation(let annotation):
                result += annotation.content.plainText

            case .annotationStart, .annotationEnd:
                break
            }
        }
        return result
    }
}
