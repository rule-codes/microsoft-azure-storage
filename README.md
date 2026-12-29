# microsoft-azure-storage

Not affiliated with or endorsed by Microsoft.

Azure Storage's Shared Key: the signature that authorizes a request to Azure's blobs, queues and files.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/microsoft-azure-storage", branch: "main")`
- `.product(name: "Microsoft Azure Storage", package: "microsoft-azure-storage")`
- `.product(name: "Microsoft Azure Storage HTTP Client", package: "microsoft-azure-storage")`, which needs `traits: ["HTTPClient"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `HTTP` here has the same name as the one of Zewo/zewo, and no alias is known to build both into one app.

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Microsoft Azure Storage` (library)
- `Microsoft Azure Storage HTTP Client` (library)

## Traits

- `HTTPClient`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Microsoft_Azure_Storage

- `Microsoft.Azure.Storage` (enum)
- `Microsoft.Azure.Storage.SharedKey` (struct)
- `Microsoft.Azure.Storage.SharedKey.Error` (enum)

## Left out

- Shared Key Lite and the older forms of the signature, before version 2015-02-21 of the service: they sign less of the request.
- The Table service, which signs another text.
- Shared access signatures: links that a key signs for a time.

## Notice

The text that is signed follows Microsoft's article "Authorize with Shared Key". The tests hold the examples of Microsoft's article on calling the storage API, and of the test of its .NET library (MIT). This package is independent of Microsoft.
