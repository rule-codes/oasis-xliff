extension OASIS.XLIFF {

    @frozen public enum Node: Sendable, Hashable {

        case unit(OASIS.XLIFF.Unit)

        case group(OASIS.XLIFF.Group)
    }
}

extension [OASIS.XLIFF.Node] {

    var units: [OASIS.XLIFF.Unit] {
        var result: [OASIS.XLIFF.Unit] = []
        for node in self {
            switch node {
            case .unit(let unit): result.append(unit)
            case .group(let group): result += group.nodes.units
            }
        }
        return result
    }
}
