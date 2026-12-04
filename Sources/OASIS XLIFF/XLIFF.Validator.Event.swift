extension OASIS.XLIFF.Validator {

    struct Event: Equatable {

        let key: String

        let id: OASIS.XLIFF.Identifier

        let reorder: OASIS.XLIFF.Code.Reorder
    }
}
