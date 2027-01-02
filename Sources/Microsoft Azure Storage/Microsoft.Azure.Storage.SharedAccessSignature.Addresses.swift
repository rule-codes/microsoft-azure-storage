public import IETF_RFC_791

extension Microsoft.Azure.Storage.SharedAccessSignature {
    public struct Addresses: Sendable, Hashable {
        public let first: IETF.RFC.`791`.IPv4.Address
        public let last: IETF.RFC.`791`.IPv4.Address?

        public init(_ first: IETF.RFC.`791`.IPv4.Address, through last: IETF.RFC.`791`.IPv4.Address? = nil) {
            self.first = first
            self.last = last
        }
    }
}

extension Microsoft.Azure.Storage.SharedAccessSignature.Addresses: Swift.CustomStringConvertible {
    public var description: String {
        last.map { "\(first)-\($0)" } ?? "\(first)"
    }
}
