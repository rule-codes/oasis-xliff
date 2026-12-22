public import W3C_XML

extension OASIS.XLIFF {

    @frozen public enum Error: Swift::Error, Equatable {

        case xml(W3C.XML.Parse.Error)

        case unexpectedRoot(String)

        case unexpectedElement(String, in: String)

        case unexpectedText(in: String)

        case missingElement(String, in: String)

        case unexpectedAttribute(String, on: String)

        case missingAttribute(String, on: String)

        case invalidValue(String, attribute: String, on: String)

        case undeclaredPrefix(String)

        case invalidCharacter(in: String)

        case duplicateIdentifier(OASIS.XLIFF.Identifier, element: String)

        case missingTargetLanguage

        case languageMismatch(element: String, expected: String, found: String)

        case invalidSkeleton

        case unknownReference(OASIS.XLIFF.Identifier, attribute: String)

        case unpairedAttribute(String, on: String)

        case unmatchedStart(OASIS.XLIFF.Identifier, element: String)

        case unmatchedEnd(OASIS.XLIFF.Identifier, element: String)

        case invalidIsolation(OASIS.XLIFF.Identifier)

        case mismatchedHint(String, code: OASIS.XLIFF.Identifier)

        case invalidHints(OASIS.XLIFF.Identifier)

        case nonReorderableSequence(OASIS.XLIFF.Identifier)

        case missingNonRemovableCode(OASIS.XLIFF.Identifier)

        case notCopyable(OASIS.XLIFF.Identifier)

        case copiedCodeWithData(OASIS.XLIFF.Identifier)

        case invalidOrder(UInt, unit: OASIS.XLIFF.Identifier)

        case stateWithoutTarget(OASIS.XLIFF.State)

        case subStateWithoutState

        case subTypeWithoutType(OASIS.XLIFF.Identifier)

        case typeMismatch(OASIS.XLIFF.Identifier)

        case invalidCommentAnnotation(OASIS.XLIFF.Identifier)

        case invalidFragment(String)
    }
}

extension OASIS.XLIFF.Error: Swift.Hashable {}
