#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_BCP_47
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

        private static func document() throws -> OASIS.XLIFF.Document {
            try OASIS.XLIFF.Document(
                sourceLanguage: try IETF.BCP.`47`.Tag("en"),
                targetLanguage: try IETF.BCP.`47`.Tag("nl"),
                files: [OASIS.XLIFF.File(id: "f1", nodes: [.unit(OASIS.XLIFF.Unit(id: "a", source: "a", target: "b"))])]
            )
        }

        @Test
        func `OASIS.XLIFF.Document.init(source:target:file:units:) measured`() throws {
            let units = [OASIS.XLIFF.Unit(id: "a", source: "a", target: "b")]
            let source = try IETF.BCP.`47`.Tag("en")
            let target = try IETF.BCP.`47`.Tag("nl")
            Self.record("OASIS.XLIFF.Document.init(source:target:file:units:)", expected: 41) {
                do throws(OASIS.XLIFF.Error) {
                    Benchmark.consume(try OASIS.XLIFF.Document(source: source, target: target, units: units))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `OASIS.XLIFF.Document.units measured`() throws {
            let document = try Self.document()
            Self.record("OASIS.XLIFF.Document.units", expected: 2) {
                Benchmark.consume(document.units)
            }
        }

        @Test
        func `OASIS.XLIFF.Document.bytes measured`() throws {
            let document = try Self.document()
            Self.record("OASIS.XLIFF.Document.bytes", expected: 35) {
                do throws(W3C.XML.Encode.Error) {
                    Benchmark.consume(try document.bytes)
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `OASIS.XLIFF.Document.targets measured`() throws {
            let document = try Self.document()
            Self.record("OASIS.XLIFF.Document.targets", expected: 5) {
                Benchmark.consume(document.targets)
            }
        }

        @Test
        func `OASIS.XLIFF.Document.target(of:) measured`() throws {
            let document = try Self.document()
            let id: OASIS.XLIFF.Identifier = "a"
            Self.record("OASIS.XLIFF.Document.target(of:)", expected: 3) {
                Benchmark.consume(document.target(of: id))
            }
        }

        @Test
        func `OASIS.XLIFF.Document.validate(prefixes:) measured`() throws {
            let document = try Self.document()
            Self.record("OASIS.XLIFF.Document.validate(prefixes:)", expected: 39) {
                do throws(OASIS.XLIFF.Error) {
                    Benchmark.consume(try document.validate())
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `OASIS.XLIFF.Document.init(parsing:prefixes:) measured`() throws {
            let bytes = try Self.document().bytes
            Self.record("OASIS.XLIFF.Document.init(parsing:prefixes:)", expected: 3483) {
                do throws(OASIS.XLIFF.Error) {
                    Benchmark.consume(try OASIS.XLIFF.Document(parsing: bytes))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `OASIS.XLIFF.Fragment.selector(_:) measured`() throws {
            let fragment = try OASIS.XLIFF.Fragment(parsing: "#f=a")
            Self.record("OASIS.XLIFF.Fragment.selector(_:)", expected: 0) {
                Benchmark.consume(fragment.selector("f"))
            }
        }

        @Test
        func `OASIS.XLIFF.Document.init(version:sourceLanguage:targetLanguage:space:language:extensions:files:prologue:epilogue:) measured`() throws {
            let source = try IETF.BCP.`47`.Tag("en")
            let files = [OASIS.XLIFF.File(id: "f1", nodes: [])]
            Self.record(
                "OASIS.XLIFF.Document.init(version:sourceLanguage:targetLanguage:space:language:extensions:files:prologue:epilogue:)",
                expected: 0
            ) {
                Benchmark.consume(OASIS.XLIFF.Document(sourceLanguage: source, files: files))
            }
        }
    }
#endif
