import IETF_BCP_47

extension OASIS.XLIFF.Validator {

    struct Context {

        var scope: OASIS.XLIFF.Scope

        var language: IETF.BCP.`47`.Tag?

        var file: OASIS.XLIFF.Identifier

        var groups: [OASIS.XLIFF.Identifier]

        var units: Set<OASIS.XLIFF.Identifier>
    }
}
