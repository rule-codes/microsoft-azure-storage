public import HTTP
import IETF_RFC_3986
public import IETF_RFC_9110

extension Microsoft.Azure.Storage.SharedAccessSignature {
    public func authorizing(_ target: HTTP.Target) throws(Error) -> HTTP.Target {
        let joined: IETF.RFC.`3986`.URI.Query
        do throws(IETF.RFC.`3986`.URI.Query.Error) {
            joined = try IETF.RFC.`3986`.URI.Query([target.query?.description ?? "", query.description].filter { !$0.isEmpty }.joined(separator: "&"))
        } catch {
            throw .text
        }
        switch target {
        case .origin(let path, _):
            return .origin(path: path, query: joined)

        case .resource(let address):
            return .resource(address.settingQuery(joined))

        case .authority, .asterisk: throw .target
        }
    }
}
