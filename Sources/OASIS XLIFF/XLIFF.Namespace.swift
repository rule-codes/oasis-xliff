import IETF_RFC_3987

extension OASIS.XLIFF {

    enum Namespace {}
}

extension OASIS.XLIFF.Namespace {

    static let core = IETF.RFC.`3987`.IRI.Reference(iri: "urn:oasis:names:tc:xliff:document:2.0")

    static let xml = IETF.RFC.`3987`.IRI.Reference(iri: "http://www.w3.org/XML/1998/namespace")

    static let formatStyle = IETF.RFC.`3987`.IRI.Reference(iri: "urn:oasis:names:tc:xliff:fs:2.0")

    static let sizeRestriction = IETF.RFC.`3987`.IRI.Reference(iri: "urn:oasis:names:tc:xliff:sizerestriction:2.0")

    static let metadata = IETF.RFC.`3987`.IRI.Reference(iri: "urn:oasis:names:tc:xliff:metadata:2.0")

    static let resourceData = IETF.RFC.`3987`.IRI.Reference(iri: "urn:oasis:names:tc:xliff:resourcedata:2.0")

    static let validation = IETF.RFC.`3987`.IRI.Reference(iri: "urn:oasis:names:tc:xliff:validation:2.0")

    static let matches = IETF.RFC.`3987`.IRI.Reference(iri: "urn:oasis:names:tc:xliff:matches:2.0")

    static let glossary = IETF.RFC.`3987`.IRI.Reference(iri: "urn:oasis:names:tc:xliff:glossary:2.0")

    static let its = IETF.RFC.`3987`.IRI.Reference(iri: "http://www.w3.org/2005/11/its")

    static let itsMapping = IETF.RFC.`3987`.IRI.Reference(iri: "urn:oasis:names:tc:xliff:itsm:2.1")
}

extension OASIS.XLIFF.Namespace {

    static func moduleElements(at point: Point) -> [IETF.RFC.`3987`.IRI.Reference: [String: Occurrence]] {
        switch point {
        case .file:
            [
                metadata: ["metadata": .once],
                resourceData: ["resourceData": .once],
                sizeRestriction: ["profiles": .once, "data": .once],
                validation: ["validation": .once],
                its: ["provenanceRecords": .repeated],
                matches: [:],
                glossary: [:],
                formatStyle: [:],
                itsMapping: [:],
            ]

        case .group:
            [
                metadata: ["metadata": .once],
                resourceData: [:],
                sizeRestriction: ["data": .once],
                validation: ["validation": .once],
                its: ["provenanceRecords": .repeated],
                matches: [:],
                glossary: [:],
                formatStyle: [:],
                itsMapping: [:],
            ]

        case .unit:
            [
                metadata: ["metadata": .once],
                resourceData: ["resourceData": .once],
                sizeRestriction: ["data": .once],
                validation: ["validation": .once],
                its: ["provenanceRecords": .repeated, "locQualityIssues": .repeated],
                matches: ["matches": .once],
                glossary: ["glossary": .once],
                formatStyle: [:],
                itsMapping: [:],
            ]
        }
    }

    static let fragmentPrefixes: Set<String> = ["mtc", "gls", "mda", "res", "ctr", "slr", "val", "its"]

    static let codeAttributes: Set<IETF.RFC.`3987`.IRI.Reference> = [formatStyle, sizeRestriction]
}
