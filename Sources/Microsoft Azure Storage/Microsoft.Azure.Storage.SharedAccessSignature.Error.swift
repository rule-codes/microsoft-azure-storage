extension Microsoft.Azure.Storage.SharedAccessSignature {
    @frozen public enum Error: Swift.Error, Hashable {
        case text
        case lineBreak
        case target
        case moment
        case permissions
        case expiry
        case services
        case resources
        case identifier
    }
}
