import Byte
import HTTP
import IETF_RFC_3339
import IETF_RFC_3986
import IETF_RFC_791
import IETF_RFC_9110
import Microsoft_Azure_Storage
import Testing

@Suite struct `Microsoft.Azure.Storage.SharedAccessSignature Tests` {}

extension `Microsoft.Azure.Storage.SharedAccessSignature Tests` {
    static let version = Microsoft.Azure.Storage.SharedAccessSignature.version

    static func terms(
        from start: String? = nil,
        addresses: Microsoft.Azure.Storage.SharedAccessSignature.Addresses? = nil,
        transport: Microsoft.Azure.Storage.SharedAccessSignature.Transport? = nil,
        encryptionScope: String? = nil
    ) throws -> Microsoft.Azure.Storage.SharedAccessSignature.Terms {
        try .init(
            start: start.map { text in try .init(text) },
            expiry: .init("2017-01-01T00:00:00Z"),
            addresses: addresses,
            transport: transport,
            encryptionScope: encryptionScope
        )
    }

    static func address(_ text: String) throws -> IETF.RFC.`791`.IPv4.Address { try .init(ascii: [Byte](utf8: text)) }

    static func grant(_ terms: Microsoft.Azure.Storage.SharedAccessSignature.Terms) -> Microsoft.Azure.Storage.SharedAccessSignature.Account {
        .init(permissions: [.read], services: [.blob], resources: [.object], terms: terms)
    }

    @Test
    func `the grant of an account is signed over the lines of the test of Microsoft's Java library`() throws {
        let address = try Self.address("10.0.0.1")
        #expect(
            try Self.grant(Self.terms(from: "2017-01-01T00:00:00Z")).text(for: "shop")
                == "shop\nr\nb\no\n2017-01-01T00:00:00Z\n2017-01-01T00:00:00Z\n\n\n\(Self.version)\n\n"
        )
        #expect(
            try Self.grant(Self.terms(addresses: .init(address))).text(for: "shop")
                == "shop\nr\nb\no\n\n2017-01-01T00:00:00Z\n10.0.0.1\n\n\(Self.version)\n\n"
        )
        #expect(
            try Self.grant(Self.terms(transport: .https)).text(for: "shop")
                == "shop\nr\nb\no\n\n2017-01-01T00:00:00Z\n\nhttps\n\(Self.version)\n\n"
        )
        #expect(
            try Self.grant(Self.terms(encryptionScope: "encryptionScope")).text(for: "shop")
                == "shop\nr\nb\no\n\n2017-01-01T00:00:00Z\n\n\n\(Self.version)\nencryptionScope\n"
        )
    }

    @Test
    func `the letters stand in Microsoft's order, and a range and both transports are written out`() throws {
        let grant = Microsoft.Azure.Storage.SharedAccessSignature.Account(
            permissions: Set(Microsoft.Azure.Storage.SharedAccessSignature.Account.Permission.allCases),
            services: [.table, .blob, .queue, .file],
            resources: [.object, .service, .container],
            terms: try Self.terms(addresses: .init(Self.address("10.0.0.1"), through: Self.address("10.0.0.9")), transport: .any)
        )
        #expect(
            try grant.text(for: "shop")
                == "shop\nrwdxylacuptfi\nbfqt\nsco\n\n2017-01-01T00:00:00Z\n10.0.0.1-10.0.0.9\nhttps,http\n\(Self.version)\n\n"
        )
    }

    @Test
    func `a signature is the key's over that text, and its query leaves out what is not stated`() throws {
        let key = try Microsoft.Azure.Storage.SharedKey(account: "shop", key: "YWNjb3VudEtleQ==")
        let grant = Self.grant(try Self.terms(transport: .https))
        let signature = try Microsoft.Azure.Storage.SharedAccessSignature(grant, by: key)
        let signed = IETF.RFC.`3986`.percentEncode(Array(key.signature(of: try grant.text(for: "shop")).utf8))
        let query = "sv=\(Self.version)&ss=b&srt=o&sp=r&se=2017-01-01T00%3A00%3A00Z&spr=https&sig=\(String(decoding: signed, as: UTF8.self))"
        #expect(signature.query.rawValue == query)
        #expect(try Microsoft.Azure.Storage.SharedAccessSignature("?" + query) == signature)
    }

    @Test
    func `a moment in another zone or with a fraction is signed in whole seconds of UTC`() throws {
        let terms = try Microsoft.Azure.Storage.SharedAccessSignature.Terms(start: .init("2026-01-01T10:00:00.75-07:00"), expiry: .init("2026-01-01T11:00:00-07:00"))
        #expect(terms.start?.rawValue == "2026-01-01T17:00:00Z")
        #expect(terms.expiry?.rawValue == "2026-01-01T18:00:00Z")
        #expect(throws: Microsoft.Azure.Storage.SharedAccessSignature.Error.moment) { try Microsoft.Azure.Storage.SharedAccessSignature.Terms(expiry: .init("9999-12-31T23:59:59-07:00")) }
    }

    @Test
    func `a grant that gives nothing, never ends or holds a line break is refused`() throws {
        let terms = try Self.terms()
        #expect(throws: Microsoft.Azure.Storage.SharedAccessSignature.Error.permissions) {
            try Microsoft.Azure.Storage.SharedAccessSignature.Account(permissions: [], services: [.blob], resources: [.object], terms: terms).text(for: "shop")
        }
        #expect(throws: Microsoft.Azure.Storage.SharedAccessSignature.Error.services) {
            try Microsoft.Azure.Storage.SharedAccessSignature.Account(permissions: [.read], services: [], resources: [.object], terms: terms).text(for: "shop")
        }
        #expect(throws: Microsoft.Azure.Storage.SharedAccessSignature.Error.resources) {
            try Microsoft.Azure.Storage.SharedAccessSignature.Account(permissions: [.read], services: [.blob], resources: [], terms: terms).text(for: "shop")
        }
        #expect(throws: Microsoft.Azure.Storage.SharedAccessSignature.Error.expiry) { try Self.grant(.init(expiry: nil)).text(for: "shop") }
        #expect(throws: Microsoft.Azure.Storage.SharedAccessSignature.Error.lineBreak) { try Self.grant(Self.terms(encryptionScope: "a\nb")).text(for: "shop") }
    }

    @Test
    func `a signature stands behind the query an address has, in either form of address`() throws {
        let signature = try Microsoft.Azure.Storage.SharedAccessSignature("?sv=2026-12-06&sig=a%2Bb%3D")
        #expect(try signature.authorizing(.init(unchecked: "/box/a?comp=tier")).reference == "/box/a?comp=tier&sv=2026-12-06&sig=a%2Bb%3D")
        let whole = HTTP.Target.resource(IETF.RFC.`3986`.URI(unchecked: "https://shop.blob.core.windows.net/box"))
        #expect(try signature.authorizing(whole).reference == "https://shop.blob.core.windows.net/box?sv=2026-12-06&sig=a%2Bb%3D")
        #expect(throws: Microsoft.Azure.Storage.SharedAccessSignature.Error.target) { try signature.authorizing(.asterisk) }
    }

    @Test
    func `a text that holds no signature is refused, and a signature is never shown`() throws {
        for text in ["", "?", "sv=2026-12-06", "sig=abc", "sv=2026-12-06&sig=", "sv=2026-12-06&sig=a b"] {
            #expect(throws: Microsoft.Azure.Storage.SharedAccessSignature.Error.text) { try Microsoft.Azure.Storage.SharedAccessSignature(text) }
        }
        let signature = try Microsoft.Azure.Storage.SharedAccessSignature("sv=2026-12-06&sig=secret")
        var shown = ""
        dump(signature, to: &shown)
        #expect(!"\(signature)\(String(reflecting: signature))\(shown)".contains("secret"))
    }
}
