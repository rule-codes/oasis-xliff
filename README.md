# oasis-xliff

An independent implementation of OASIS XLIFF. Not affiliated with, endorsed by or certified by OASIS.

Use this package when you hand words to translators and take their translations back in XLIFF 2.1, the OASIS XML Localisation Interchange File Format.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/oasis-xliff", branch: "main")`
- `.product(name: "OASIS XLIFF", package: "oasis-xliff")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `OASIS XLIFF` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### OASIS_XLIFF

- `OASIS.XLIFF` (enum)
- `OASIS.XLIFF.Annotation` (struct)
- `OASIS.XLIFF.Annotation.End` (struct)
- `OASIS.XLIFF.Annotation.Kind` (enum)
- `OASIS.XLIFF.Annotation.Start` (struct)
- `OASIS.XLIFF.Code` (enum)
- `OASIS.XLIFF.Code.End` (struct)
- `OASIS.XLIFF.Code.Kind` (enum)
- `OASIS.XLIFF.Code.Reorder` (enum)
- `OASIS.XLIFF.Code.Spanning` (struct)
- `OASIS.XLIFF.Code.Standalone` (struct)
- `OASIS.XLIFF.Code.Start` (struct)
- `OASIS.XLIFF.CodePoint` (struct)
- `OASIS.XLIFF.Data` (struct)
- `OASIS.XLIFF.Direction` (enum)
- `OASIS.XLIFF.Document` (struct)
- `OASIS.XLIFF.Error` (enum)
- `OASIS.XLIFF.Extensions` (struct)
- `OASIS.XLIFF.File` (struct)
- `OASIS.XLIFF.Fragment` (struct)
- `OASIS.XLIFF.Fragment.Selector` (struct)
- `OASIS.XLIFF.Group` (struct)
- `OASIS.XLIFF.Identifier` (struct)
- `OASIS.XLIFF.Ignorable` (struct)
- `OASIS.XLIFF.Inline` (enum)
- `OASIS.XLIFF.Node` (enum)
- `OASIS.XLIFF.Note` (struct)
- `OASIS.XLIFF.Note.Subject` (enum)
- `OASIS.XLIFF.Segment` (struct)
- `OASIS.XLIFF.Skeleton` (struct)
- `OASIS.XLIFF.Source` (struct)
- `OASIS.XLIFF.Space` (enum)
- `OASIS.XLIFF.State` (enum)
- `OASIS.XLIFF.Target` (struct)
- `OASIS.XLIFF.Unit` (struct)
- `OASIS.XLIFF.Unit.Part` (enum)
- `OASIS.XLIFF.Version` (enum)

## Notice

The tests read the documents of the OASIS XLIFF TC's XLIFF 2.1 test suite, from `xliff-21/test-suite` in [oasis-tcs/xliff-xliff-22](https://github.com/oasis-tcs/xliff-xliff-22), contributed under the OASIS IPR Policy. Copyright © OASIS Open.
