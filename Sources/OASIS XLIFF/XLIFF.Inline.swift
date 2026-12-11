extension OASIS.XLIFF {

    @frozen public indirect enum Inline: Sendable, Hashable {

        case text(String)

        case codePoint(OASIS.XLIFF.CodePoint)

        case standalone(OASIS.XLIFF.Code.Standalone)

        case spanning(OASIS.XLIFF.Code.Spanning)

        case start(OASIS.XLIFF.Code.Start)

        case end(OASIS.XLIFF.Code.End)

        case annotation(OASIS.XLIFF.Annotation)

        case annotationStart(OASIS.XLIFF.Annotation.Start)

        case annotationEnd(OASIS.XLIFF.Annotation.End)
    }
}

extension OASIS.XLIFF.Inline {

    public static func content(_ text: String) -> [OASIS.XLIFF.Inline] {
        var result: [OASIS.XLIFF.Inline] = []
        var run = ""
        for scalar in OASIS.XLIFF.scalars(text) {
            if W3C.XML.isChar(scalar) {
                run.unicodeScalars.append(scalar)
            } else {
                if !run.isEmpty {
                    result.append(.text(run))
                    run = ""
                }
                result.append(.codePoint(OASIS.XLIFF.CodePoint(scalar.value)))
            }
        }
        if !run.isEmpty {
            result.append(.text(run))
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
