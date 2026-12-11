extension OASIS.XLIFF.Unit {

    @frozen public enum Part: Sendable, Hashable {

        case segment(OASIS.XLIFF.Segment)

        case ignorable(OASIS.XLIFF.Ignorable)
    }
}

extension OASIS.XLIFF.Unit.Part {

    public var id: OASIS.XLIFF.Identifier? {
        switch self {
        case .segment(let segment): segment.id
        case .ignorable(let ignorable): ignorable.id
        }
    }

    public var source: OASIS.XLIFF.Source {
        switch self {
        case .segment(let segment): segment.source
        case .ignorable(let ignorable): ignorable.source
        }
    }

    public var target: OASIS.XLIFF.Target? {
        switch self {
        case .segment(let segment): segment.target
        case .ignorable(let ignorable): ignorable.target
        }
    }
}
