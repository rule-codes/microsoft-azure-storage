#if HTTPClient
    import Byte
    import Cardinal
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_5322
    import IETF_RFC_9110
    public import Microsoft_Azure_Storage

    extension HTTP.Client {
        public func signed(by key: Microsoft.Azure.Storage.SharedKey, now: @escaping @Sendable () -> Int) -> Self {
            prepared(knowing: { request, presence throws(HTTP.Client.Error) in
                guard case .resource = request.target else { throw .malformed }
                let length = try Self.length(of: request, presence)
                var signed = request
                let dated = HTTP.Field.Name(unchecked: "x-ms-date")
                for name in [HTTP.Field.Name.authorization, .date, dated] { signed.headers.remove(name) }
                signed.headers.append(HTTP.Field(dateTime: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: Int64(now())), name: dated))
                let authorization = key.authorization(of: signed, length: length)
                signed.headers.append(HTTP.Field(name: .authorization, value: .init(unchecked: authorization)))
                return signed
            })
        }

        private static func length(
            of request: HTTP.Message.Request<[Byte]>,
            _ presence: HTTP.Client.Body.Presence
        ) throws(HTTP.Client.Error) -> Cardinal {
            switch presence {
            case .absent, .whole: return Cardinal(UInt(request.content?.count ?? 0))

            case .streamed(let length):
                if let length { return length }
                guard let stated = request.headers[.contentLength].first.flatMap({ UInt($0.text) }) else { throw .streamedBody }
                return Cardinal(stated)
            }
        }
    }
#endif
