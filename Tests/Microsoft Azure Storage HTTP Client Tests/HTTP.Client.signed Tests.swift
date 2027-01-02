#if HTTPClient
    import Byte
    import Cardinal
    import HTTP
    import HTTP_Client
    import IETF_RFC_3986
    import IETF_RFC_9110
    import Microsoft_Azure_Storage
    import Microsoft_Azure_Storage_HTTP_Client
    import Testing

    @Suite struct `HTTP.Client.signed Tests` {}

    extension `HTTP.Client.signed Tests` {
        actor Wire {
            var sent: [HTTP.Message.Request<[Byte]>] = []

            func add(_ request: HTTP.Message.Request<[Byte]>) { sent.append(request) }
        }

        static func sent(_ request: HTTP.Message.Request<[Byte]>) async throws -> (request: HTTP.Message.Request<[Byte]>, key: Microsoft.Azure.Storage.SharedKey) {
            let wire = Wire()
            let key = try Microsoft.Azure.Storage.SharedKey(account: "shop", key: "YWNjb3VudEtleQ==")
            let client = HTTP.Client { request throws(HTTP.Client.Error) in
                await wire.add(request)
                return HTTP.Message.Response(status: .ok, headers: [], content: [])
            }.signed(by: key, now: { 1_510_895_808 })
            _ = try await client.send(request)
            return (try #require(await wire.sent.first), key)
        }

        static func request(_ method: HTTP.Method, _ headers: [(String, String)] = [], body: String? = nil) -> HTTP.Message.Request<[Byte]> {
            let address = IETF.RFC.`3986`.URI(unchecked: "https://shop.blob.core.windows.net/box/a?comp=block")
            var request = HTTP.Message.Request<[Byte]>(method: method, target: .resource(address))
            for (name, value) in headers { request.headers.append(HTTP.Field(name: .init(unchecked: name), value: .init(unchecked: value))) }
            request.content = body.map { [Byte](bitPatterns: $0.utf8) }
            return request
        }

        @Test
        func `a request is dated, and signed over its headers and the length of its body`() async throws {
            let (sent, key) = try await Self.sent(Self.request(.put, [("x-ms-version", "2026-12-06")], body: "hello"))
            #expect(sent.headers[.init(unchecked: "x-ms-date")].map(\.text) == ["Fri, 17 Nov 2017 05:16:48 GMT"])
            let text = "PUT\n\n\n5\n\n\n\n\n\n\n\n\nx-ms-date:Fri, 17 Nov 2017 05:16:48 GMT\nx-ms-version:2026-12-06\n/shop/box/a\ncomp:block"
            #expect(key.text(for: sent, length: Cardinal(5)) == text)
            #expect(sent.headers[.authorization].map(\.text) == ["SharedKey shop:\(key.signature(of: text))"])
            #expect(sent.content?.count == 5)
        }

        @Test
        func `a request that was signed before is signed anew, and has one date and one signature`() async throws {
            let old = ["Authorization", "Date", "x-ms-date"].map { ($0, "old") }
            let (again, _) = try await Self.sent(Self.request(.get, old))
            let (made, _) = try await Self.sent(Self.request(.get))
            #expect(again == made)
        }

        static func uploaded(_ headers: [(String, String)]) async throws -> (request: HTTP.Message.Request<[Byte]>, key: Microsoft.Azure.Storage.SharedKey) {
            let wire = Wire()
            let key = try Microsoft.Azure.Storage.SharedKey(account: "shop", key: "YWNjb3VudEtleQ==")
            let client = HTTP.Client { request throws(HTTP.Client.Error) in
                await wire.add(request)
                return HTTP.Message.Response(status: .ok, headers: [], content: [])
            }.signed(by: key, now: { 1_510_895_808 })
            let whole = Self.request(.put, headers)
            var request = HTTP.Message.Request<HTTP.Client.Body>(method: whole.method, target: whole.target)
            request.headers = whole.headers
            request.content = HTTP.Client.Body(chunks: [[Byte](utf8: "hel"), [Byte](utf8: "lo")])
            _ = try await client.stream(uploading: request)
            return (try #require(await wire.sent.first), key)
        }

        @Test
        func `an upload of no known length is signed over the length it states`() async throws {
            let (sent, key) = try await Self.uploaded([("Content-Length", "5")])
            #expect(sent.headers[.authorization].map(\.text) == ["SharedKey shop:\(key.signature(of: key.text(for: sent, length: Cardinal(5))))"])
        }

        @Test
        func `an upload of no known length that states none is refused`() async throws {
            await #expect(throws: HTTP.Client.Error.streamedBody) { try await Self.uploaded([]) }
        }

        @Test
        func `a request without an address is refused, since its account's host is unknown`() async throws {
            await #expect(throws: HTTP.Client.Error.malformed) { try await Self.sent(HTTP.Message.Request<[Byte]>(method: .options, target: .asterisk)) }
        }

        @Test
        func `a shared access signature is sent in the address, and no key signs the request`() async throws {
            let wire = Wire()
            let client = HTTP.Client { request throws(HTTP.Client.Error) in
                await wire.add(request)
                return HTTP.Message.Response(status: .ok, headers: [], content: [])
            }.authorized(by: try Microsoft.Azure.Storage.SharedAccessSignature("sv=2026-12-06&sig=abc"))
            _ = try await client.send(Self.request(.get))
            let sent = try #require(await wire.sent.first)
            #expect(sent.target.reference == "https://shop.blob.core.windows.net/box/a?comp=block&sv=2026-12-06&sig=abc")
            #expect(sent.headers[.authorization].isEmpty)
        }
    }
#endif
