#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import HTTP
    import HTTP_Client
    import Microsoft_Azure_Storage
    import Microsoft_Azure_Storage_HTTP_Client
    import Testing

    extension Allocations {
        @Test
        func `HTTP.Client.signed(by:now:) keeps what it signs with and both sends`() throws {
            let client = HTTP.Client(send: { _ throws(HTTP.Client.Error) in throw .unreachable })
            let key = try Microsoft.Azure.Storage.SharedKey(account: "a", key: "YWNjb3VudEtleQ==")
            // CEILING: What it signs with, the plain send, the streaming send, the upload, and one to keep the client it was made from.
            Self.record("HTTP.Client.signed(by:now:)", expected: 5) { Benchmark.consume(client.signed(by: key, now: { 1 })) }
        }
    }
#endif
