extension OASIS.XLIFF {

    @frozen public struct Identifier: Sendable, Hashable {

        public let value: String

        public init(_ value: String) {
            self.value = value
        }
    }
}

extension OASIS.XLIFF.Identifier: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self.init(value)
    }
}

extension OASIS.XLIFF.Identifier: CustomStringConvertible {

    public var description: String { value }
}

extension OASIS.XLIFF.Identifier {

    var isToken: Bool {
        !value.isEmpty && OASIS.XLIFF.scalars(of: value, satisfy: W3C.XML.isNameChar)
    }
}
