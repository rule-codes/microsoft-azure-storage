extension Microsoft.Azure.Storage.SharedAccessSignature.Account {
    @frozen public enum Service: String, Hashable, CaseIterable {
        case blob = "b"
        case file = "f"
        case queue = "q"
        case table = "t"
    }
}
