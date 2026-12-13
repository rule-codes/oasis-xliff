#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import OASIS_XLIFF
    import Testing

    extension Allocations {
        @Test
        func `OASIS.XLIFF.Source.init(_:) keeps its content array`() {
            Self.record("OASIS.XLIFF.Source.init(_:)", expected: 1) {
                Benchmark.consume(OASIS.XLIFF.Source("a"))
            }
        }

        @Test
        func `OASIS.XLIFF.Target.init(_:) keeps its content array`() {
            Self.record("OASIS.XLIFF.Target.init(_:)", expected: 1) {
                Benchmark.consume(OASIS.XLIFF.Target("a"))
            }
        }

        @Test
        func `OASIS.XLIFF.Unit.init(id:source:target:notes:) keeps its parts and contents`() {
            Self.record("OASIS.XLIFF.Unit.init(id:source:target:notes:)", expected: 3) {
                Benchmark.consume(OASIS.XLIFF.Unit(id: "a", source: "a", target: "b"))
            }
        }
    }
#endif
