#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import HTTP
    import IETF_RFC_3986
    import IETF_RFC_9110
    import Microsoft_Azure_Storage
    import Testing

    extension Allocations {
        static let request = HTTP.Message.Request<Never>(
            method: .get,
            target: .resource(IETF.RFC.`3986`.URI(unchecked: "https://a.blob.core.windows.net/box?restype=container&comp=list")),
            headers: [
                HTTP.Field(name: .init(unchecked: "x-ms-date"), value: .init(unchecked: "Fri, 17 Nov 2017 05:16:48 GMT")),
                HTTP.Field(name: .init(unchecked: "x-ms-version"), value: .init(unchecked: "2026-12-06")),
            ]
        )

        @Test
        func `Microsoft.Azure.Storage.SharedKey signs a request`() throws {
            let key = try Microsoft.Azure.Storage.SharedKey(account: "a", key: "YWNjb3VudEtleQ==")
            let text = key.text(for: Self.request, length: .zero)
            // CEILING: the headers and the query are gathered by name and sorted, and each line of the text is a string of its own.
            Self.record("Microsoft.Azure.Storage.SharedKey.text(for:length:)", expected: 42) {
                Benchmark.consume(key.text(for: Self.request, length: .zero))
            }
            // CEILING: the keyed hash of ietf-rfc-2104 takes and gives arrays, and the code is written as Base64.
            Self.record("Microsoft.Azure.Storage.SharedKey.signature(of:)", expected: 6) { Benchmark.consume(key.signature(of: text)) }
            // CEILING: the text and the signature, and the header's own text.
            Self.record("Microsoft.Azure.Storage.SharedKey.authorization(of:length:)", expected: 49) {
                Benchmark.consume(key.authorization(of: Self.request, length: .zero))
            }
        }

        @Test
        func `Microsoft.Azure.Storage.SharedKey is made of a name and Base64, and shows the name`() throws {
            let key = try Microsoft.Azure.Storage.SharedKey(account: "a", key: "YWNjb3VudEtleQ==")
            // CEILING: the key's bytes, once as they are read and once as they are kept.
            Self.record("Microsoft.Azure.Storage.SharedKey.init(account:key:)", expected: 2) {
                do throws(Microsoft.Azure.Storage.SharedKey.Error) {
                    Benchmark.consume(try Microsoft.Azure.Storage.SharedKey(account: "a", key: "YWNjb3VudEtleQ=="))
                } catch {}
            }
            // CEILING: the standard library's mirror.
            Self.record("Microsoft.Azure.Storage.SharedKey.customMirror", expected: 4) { Benchmark.consume(key.customMirror) }
            // CEILING: the string, which outgrows its first room once.
            Self.record("Microsoft.Azure.Storage.SharedKey.description", expected: 2) { Benchmark.consume(key.description) }
            // CEILING: one string.
            Self.record("Microsoft.Azure.Storage.SharedKey.debugDescription", expected: 1) { Benchmark.consume(key.debugDescription) }
        }
    }
#endif
