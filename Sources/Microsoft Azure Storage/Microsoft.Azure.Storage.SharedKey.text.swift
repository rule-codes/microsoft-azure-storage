import Byte
public import Cardinal
public import HTTP
import IETF_RFC_3986
public import IETF_RFC_9110

extension Microsoft.Azure.Storage.SharedKey {
    public func text<Content>(for request: HTTP.Message.Request<Content>, length: Cardinal) -> String {
        let headers = request.headers
        let isDated = !headers[Self.date].isEmpty
        var lines = [request.method.description]
        for name in [HTTP.Field.Name.contentEncoding, .contentLanguage] { lines.append(Self.value(of: name, in: headers)) }
        lines.append(length == .zero ? "" : "\(length)")
        for name in [HTTP.Field.Name(unchecked: "Content-MD5"), .contentType] { lines.append(Self.value(of: name, in: headers)) }
        lines.append(isDated ? "" : Self.value(of: .date, in: headers))
        for name in [HTTP.Field.Name.ifModifiedSince, .ifMatch, .ifNoneMatch, .ifUnmodifiedSince, .range] {
            lines.append(Self.value(of: name, in: headers))
        }
        lines += Self.canonical(headers)
        lines += resource(of: request.target)
        return lines.joined(separator: "\n")
    }

    static let date = HTTP.Field.Name(unchecked: "x-ms-date")

    private static func value(of name: HTTP.Field.Name, in headers: HTTP.Message.Headers) -> String {
        headers[name].map(\.text).joined(separator: ",")
    }

    private static func canonical(_ headers: HTTP.Message.Headers) -> [String] {
        var values: [String: [String]] = [:]
        for field in headers {
            let name = field.name.description.lowercased()
            if name.hasPrefix("x-ms-") { values[name, default: []].append(field.value.text) }
        }
        return values.sorted { precedes($0.key, $1.key) }.map { "\($0.key):\($0.value.joined(separator: ","))" }
    }

    static func precedes(_ first: String, _ second: String) -> Bool {
        let weights = (first.utf8.compactMap(weight), second.utf8.compactMap(weight))
        guard weights.0 == weights.1 else { return weights.0.lexicographicallyPrecedes(weights.1) }
        let differing = zip(first.utf8, second.utf8).first { $0 != $1 }
        return differing.map { weight($0.0) != nil } ?? (first.utf8.count < second.utf8.count)
    }

    private static func weight(_ byte: UInt8) -> Int? {
        switch byte {
        case 0x27, 0x2D: nil
        case 0x2B: 0x100
        case 0x30...0x39: 0x200 + Int(byte)
        case 0x61...0x7A: 0x300 + Int(byte)
        default: Int(byte)
        }
    }

    private func resource(of target: HTTP.Target) -> [String] {
        let reference = target.reference ?? ""
        let start =
            if let scheme = reference.firstRange(of: "://") {
                reference[scheme.upperBound...].drop { $0 != "/" && $0 != "?" }
            } else {
                reference[...]
            }
        let path = start.prefix { $0 != "?" }
        var values: [String: [String]] = [:]
        for pair in start.drop(while: { $0 != "?" }).dropFirst().split(separator: "&") {
            let name = Self.decoded(pair.prefix { $0 != "=" }).lowercased()
            values[name, default: []].append(Self.decoded(pair.drop { $0 != "=" }.dropFirst()))
        }
        return ["/\(account)\(path.isEmpty ? "/" : path)"]
            + values.sorted { $0.key < $1.key }.map { "\($0.key):\($0.value.sorted().joined(separator: ","))" }
    }

    private static func decoded(_ text: Substring) -> String {
        String(decoding: IETF.RFC.`3986`.percentDecode(text.utf8), as: UTF8.self)
    }
}
