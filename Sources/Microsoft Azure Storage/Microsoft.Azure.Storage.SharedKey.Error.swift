extension Microsoft.Azure.Storage.SharedKey {
    @frozen public enum Error: Swift.Error, Hashable {
        case account
        case key
    }
}
