extension Microsoft.Azure.Storage.SharedAccessSignature {
    @frozen public enum Transport: String, Hashable {
        case https
        case any = "https,http"
    }
}
