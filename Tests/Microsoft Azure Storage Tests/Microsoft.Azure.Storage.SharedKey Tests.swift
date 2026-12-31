import Cardinal
import HTTP
import IETF_RFC_3986
import IETF_RFC_9110
import Microsoft_Azure_Storage
import Testing

@Suite struct `Microsoft.Azure.Storage.SharedKey Tests` {}

extension `Microsoft.Azure.Storage.SharedKey Tests` {
    static func request(
        _ address: String,
        _ headers: [(String, String)] = [],
        by method: HTTP.Method = .get
    ) -> HTTP.Message.Request<Never> {
        var request = HTTP.Message.Request<Never>(method: method, target: .resource(IETF.RFC.`3986`.URI(unchecked: address)))
        for (name, value) in headers { request.headers.append(HTTP.Field(name: .init(unchecked: name), value: .init(unchecked: value))) }
        return request
    }

    static func text(
        _ account: String,
        _ request: HTTP.Message.Request<Never>,
        length: Cardinal = .zero
    ) throws -> String {
        try Microsoft.Azure.Storage.SharedKey(account: account, key: "YWNjb3VudEtleQ==").text(for: request, length: length)
    }

    @Test
    func `listing containers and blobs is signed as in Microsoft's article`() throws {
        let containers = Self.request(
            "http://contosorest.blob.core.windows.net/?comp=list",
            [("x-ms-version", "2017-07-29"), ("x-ms-date", "Fri, 17 Nov 2017 01:07:37 GMT")]
        )
        #expect(
            try Self.text("contosorest", containers)
                == "GET\n\n\n\n\n\n\n\n\n\n\n\nx-ms-date:Fri, 17 Nov 2017 01:07:37 GMT\nx-ms-version:2017-07-29\n/contosorest/\ncomp:list"
        )
        let blobs = Self.request(
            "http://contosorest.blob.core.windows.net/container-1?restype=container&comp=list",
            [("x-ms-date", "Fri, 17 Nov 2017 05:16:48 GMT"), ("x-ms-version", "2017-07-29")]
        )
        let lines = "x-ms-date:Fri, 17 Nov 2017 05:16:48 GMT\nx-ms-version:2017-07-29\n/contosorest/container-1\ncomp:list\nrestype:container"
        #expect(try Self.text("contosorest", blobs) == "GET\n\n\n\n\n\n\n\n\n\n\n\n" + lines)
    }

    static let sent = [
        ("x-ms-version", "2021-10-04"), ("Accept-Ranges", "bytes"), ("Accept", "application/xml"), ("ETag", "\"0x8DAB6A893E4304F\""),
        ("Server", "Windows-Azure-Blob/1.0,Microsoft-HTTPAPI/2.0"), ("x-ms-request-id", "a12bc899-001e-003a-3a91-e8439e000000"),
        ("x-ms-client-request-id", "8f978611-738a-4cd4-a318-33b2f31068d9"), ("x-ms-creation-time", "Tue, 25 Oct 2022 16:47:17 GMT"),
        ("x-ms-Return-Client-request-id", "true"), ("x-ms-blob-content-md5", "2OD7XGeI0jSOrsBn8ZwHTw=="), ("x-ms-lease-status", "unlocked"),
        ("x-ms-meta-foo", "bar"), ("x-ms-meta-meta", "data"), ("x-ms-meta-Capital", "letter"), ("x-ms-meta-UPPER", "case"),
        ("x-ms-enable-snapshot-virtual-directory-access", "true"), ("x-ms-enabled-protocols", "NFS"),
        ("x-ms-date", "Wed, 23 Feb 2022 02:39:43 GMT"),
    ]

    @Test
    func `the headers of Microsoft's own test are signed in its order, in which a hyphen counts for nothing`() throws {
        let request = Self.request("http://dummyaccount.blob.core.windows.net", Self.sent)
        let expected = """
            GET











            x-ms-blob-content-md5:2OD7XGeI0jSOrsBn8ZwHTw==
            x-ms-client-request-id:8f978611-738a-4cd4-a318-33b2f31068d9
            x-ms-creation-time:Tue, 25 Oct 2022 16:47:17 GMT
            x-ms-date:Wed, 23 Feb 2022 02:39:43 GMT
            x-ms-enabled-protocols:NFS
            x-ms-enable-snapshot-virtual-directory-access:true
            x-ms-lease-status:unlocked
            x-ms-meta-capital:letter
            x-ms-meta-foo:bar
            x-ms-meta-meta:data
            x-ms-meta-upper:case
            x-ms-request-id:a12bc899-001e-003a-3a91-e8439e000000
            x-ms-return-client-request-id:true
            x-ms-version:2021-10-04
            /accountName/
            """
        #expect(try Self.text("accountName", request) == expected)
        let key = try Microsoft.Azure.Storage.SharedKey(account: "accountName", key: "YWNjb3VudEtleQ==")
        #expect(key.authorization(of: request, length: .zero) == "SharedKey accountName:Wjhed5+kLPnT9/EhIgKd7e0y/AEau6G4KKxrUqZxA8s=")
    }

    @Test
    func `each header that Microsoft names has its own line, and the date is left to x-ms-date`() throws {
        let headers = [
            ("Range", "bytes=0-9"), ("If-Unmodified-Since", "f"), ("If-None-Match", "e"), ("If-Match", "d"), ("If-Modified-Since", "c"),
            ("Date", "now"), ("Content-Type", "text/plain"), ("Content-MD5", "b"), ("Content-Language", "nl"), ("Content-Encoding", "gzip"),
        ]
        let address = "https://a.blob.core.windows.net/box/b"
        #expect(
            try Self.text("a", Self.request(address, headers, by: .put), length: Cardinal(11))
                == "PUT\ngzip\nnl\n11\nb\ntext/plain\nnow\nc\nd\ne\nf\nbytes=0-9\n/a/box/b"
        )
        #expect(
            try Self.text("a", Self.request(address, headers + [("x-ms-date", "then")], by: .put), length: Cardinal(11))
                == "PUT\ngzip\nnl\n11\nb\ntext/plain\n\nc\nd\ne\nf\nbytes=0-9\nx-ms-date:then\n/a/box/b"
        )
    }

    @Test
    func `a path is signed as it is sent, and a query by its decoded names and values, in order`() throws {
        let request = Self.request("https://a.blob.core.windows.net/box/a%20b/c?Restype=container&include=snapshots&include=metadata&prefix=a%2Fb%20c")
        #expect(
            try Self.text("a", request).hasSuffix("\n/a/box/a%20b/c\ninclude:metadata,snapshots\nprefix:a/b c\nrestype:container")
        )
        let local = Self.request("http://127.0.0.1:10000/devstoreaccount1/box?comp=list")
        #expect(try Self.text("devstoreaccount1", local).hasSuffix("\n/devstoreaccount1/devstoreaccount1/box\ncomp:list"))
    }

    @Test
    func `of two header names that differ by a hyphen alone, the one without it comes first`() throws {
        let request = Self.request("https://a.blob.core.windows.net/", [("x-ms-meta-a-b", "1"), ("x-ms-meta-ab", "2")])
        #expect(try Self.text("a", request).contains("\nx-ms-meta-ab:2\nx-ms-meta-a-b:1\n"))
    }

    @Test
    func `a header sent more than once is signed once, with its values joined`() throws {
        let request = Self.request("https://a.blob.core.windows.net/", [("x-ms-meta-a", "1"), ("X-Ms-Meta-A", "2")])
        #expect(try Self.text("a", request).contains("\nx-ms-meta-a:1,2\n"))
    }

    @Test
    func `a key that is no Base64 and an account that is no name are refused, and the key is never shown`() throws {
        #expect(throws: Microsoft.Azure.Storage.SharedKey.Error.key) { try Microsoft.Azure.Storage.SharedKey(account: "a", key: "no key") }
        #expect(throws: Microsoft.Azure.Storage.SharedKey.Error.key) { try Microsoft.Azure.Storage.SharedKey(account: "a", key: "") }
        #expect(throws: Microsoft.Azure.Storage.SharedKey.Error.account) { try Microsoft.Azure.Storage.SharedKey(account: "a/b", key: "YWNjb3VudEtleQ==") }
        #expect(throws: Microsoft.Azure.Storage.SharedKey.Error.account) { try Microsoft.Azure.Storage.SharedKey(account: "", key: "YWNjb3VudEtleQ==") }
        let key = try Microsoft.Azure.Storage.SharedKey(account: "shop", key: "YWNjb3VudEtleQ==")
        var shown = ""
        dump(key, to: &shown)
        for text in ["\(key)", String(reflecting: key), shown] {
            #expect(text.contains("shop"))
            #expect(!text.contains("97"))
            #expect(!text.contains("YWNj"))
        }
    }
}
