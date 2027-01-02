extension Microsoft.Azure.Storage.SharedAccessSignature.Account {
    @frozen public enum Resource: String, Hashable, CaseIterable {
        case service = "s"
        case container = "c"
        case object = "o"
    }
}
