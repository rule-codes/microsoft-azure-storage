public import IETF_RFC_3986

extension Microsoft.Azure.Storage {
    public struct SharedAccessSignature: Sendable, Hashable {
        public let query: IETF.RFC.`3986`.URI.Query

        init(unchecked query: IETF.RFC.`3986`.URI.Query) {
            self.query = query
        }
    }
}

extension Microsoft.Azure.Storage.SharedAccessSignature {
    public static let version = "2026-12-06"

    public init(_ text: String) throws(Error) {
        do throws(IETF.RFC.`3986`.URI.Query.Error) {
            query = try IETF.RFC.`3986`.URI.Query(text.hasPrefix("?") ? text.dropFirst() : text[...])
        } catch {
            throw .text
        }
        for name in ["sv", "sig"] {
            guard query.parameters.contains(where: { $0.key == name && $0.value?.isEmpty == false }) else { throw .text }
        }
    }

    public init(
        signing lines: [String],
        as fields: [(name: String, value: String)],
        by key: Microsoft.Azure.Storage.SharedKey
    ) throws(Error) {
        let signature = key.signature(of: try Self.text(of: lines))
        let parameters = (fields + [(name: "sig", value: signature)]).filter { !$0.value.isEmpty }
        do throws(IETF.RFC.`3986`.URI.Query.Error) {
            query = try IETF.RFC.`3986`.URI.Query(
                parameters.map { ($0.name, String(decoding: IETF.RFC.`3986`.percentEncode(Array($0.value.utf8)), as: UTF8.self)) }
            )
        } catch {
            throw .text
        }
    }

    public static func text(of lines: [String]) throws(Error) -> String {
        guard !lines.contains(where: { $0.utf8.contains(UInt8(ascii: "\n")) }) else { throw .lineBreak }
        return lines.joined(separator: "\n")
    }
}

extension Microsoft.Azure.Storage.SharedAccessSignature: Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible {
    public var description: String { "Microsoft.Azure.Storage.SharedAccessSignature(redacted)" }

    public var debugDescription: String { description }
}

#if !hasFeature(Embedded)
    extension Microsoft.Azure.Storage.SharedAccessSignature: Swift.CustomReflectable {
        public var customMirror: Mirror { Mirror(self, children: [], displayStyle: .struct) }
    }
#endif
