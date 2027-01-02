import Byte
import CPU
public import Cardinal
public import HTTP
import IETF_RFC_2104
import IETF_RFC_3986
import IETF_RFC_4648
public import IETF_RFC_9110

extension Microsoft.Azure.Storage {
    public struct SharedKey: Sendable, Equatable {
        public let account: String
        let key: [UInt8]

        public init(account: String, key: String) throws(Error) {
            guard !account.isEmpty, account.utf8.allSatisfy(Self.isNamed) else { throw .account }
            let bytes: [Byte]
            do throws(IETF.RFC.`4648`.Error) {
                bytes = try IETF.RFC.`4648`.Base64.Bytes(key).bytes
            } catch {
                throw .key
            }
            guard !bytes.isEmpty else { throw .key }
            self.account = account
            self.key = bytes.map(\.bitPattern)
        }
    }
}

extension Microsoft.Azure.Storage.SharedKey {
    private static func isNamed(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x30...0x39, 0x41...0x5A, 0x61...0x7A, 0x2D: true
        default: false
        }
    }
}

extension Microsoft.Azure.Storage.SharedKey: Swift.Hashable {}

extension Microsoft.Azure.Storage.SharedKey: Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible {
    public var description: String { "Microsoft.Azure.Storage.SharedKey(account: \(account))" }

    public var debugDescription: String { description }
}

#if !hasFeature(Embedded)
    extension Microsoft.Azure.Storage.SharedKey: Swift.CustomReflectable {
        public var customMirror: Mirror { Mirror(self, children: ["account": account]) }
    }
#endif

extension Microsoft.Azure.Storage.SharedKey {
    public func authorization<Content>(of request: HTTP.Message.Request<Content>, length: Cardinal) -> String {
        "SharedKey \(account):\(signature(of: text(for: request, length: length)))"
    }

    public func signed<Content>(
        _ request: HTTP.Message.Request<Content>,
        length: Cardinal,
        at date: IETF.RFC.`9110`.Date
    ) -> HTTP.Message.Request<Content> {
        var signed = request
        for name in [HTTP.Field.Name.authorization, .date, Self.date] { signed.headers.remove(name) }
        signed.headers.append(HTTP.Field(name: Self.date, value: .init(unchecked: date.description)))
        let authorization = authorization(of: signed, length: length)
        signed.headers.append(HTTP.Field(name: .authorization, value: .init(unchecked: authorization)))
        return signed
    }

    public func signature(of text: String) -> String {
        CPU.Secret.mark(key.span.bytes)
        let code: [UInt8] = IETF.RFC.`2104`.HMAC(.sha256).code(for: Array(text.utf8), key: key)
        CPU.Secret.release(code.span.bytes)
        return IETF.RFC.`4648`.Base64.Bytes(bytes: [Byte](bitPatterns: code)).text
    }
}
