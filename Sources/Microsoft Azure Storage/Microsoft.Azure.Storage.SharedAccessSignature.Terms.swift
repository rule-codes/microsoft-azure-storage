import Calendar_Gregorian
public import IETF_RFC_3339

extension Microsoft.Azure.Storage.SharedAccessSignature {
    public struct Terms: Sendable, Hashable {
        public let start: IETF.RFC.`3339`.DateTime?
        public let expiry: IETF.RFC.`3339`.DateTime?
        public let addresses: Addresses?
        public let transport: Transport?
        public let encryptionScope: String?

        public init(
            start: IETF.RFC.`3339`.DateTime? = nil,
            expiry: IETF.RFC.`3339`.DateTime?,
            addresses: Addresses? = nil,
            transport: Transport? = nil,
            encryptionScope: String? = nil
        ) throws(Error) {
            self.start = if let start { try Self.whole(start) } else { nil }
            self.expiry = if let expiry { try Self.whole(expiry) } else { nil }
            self.addresses = addresses
            self.transport = transport
            self.encryptionScope = encryptionScope
        }
    }
}

extension Microsoft.Azure.Storage.SharedAccessSignature.Terms {
    public var fields: [(name: String, value: String)] {
        [
            (name: "st", value: start?.description ?? ""), (name: "se", value: expiry?.description ?? ""),
            (name: "sip", value: addresses?.description ?? ""), (name: "spr", value: transport?.rawValue ?? ""),
            (name: "ses", value: encryptionScope ?? ""),
        ]
    }

    private static func whole(_ moment: IETF.RFC.`3339`.DateTime) throws(Microsoft.Azure.Storage.SharedAccessSignature.Error) -> IETF.RFC.`3339`.DateTime {
        let seconds = Int64(truncatingIfNeeded: moment.time.seconds) - Int64(moment.offset.seconds)
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try IETF.RFC.`3339`.DateTime(time: Calendar.Gregorian.Moment(secondsSinceEpoch: seconds), offset: .utc)
        } catch {
            throw .moment
        }
    }
}
