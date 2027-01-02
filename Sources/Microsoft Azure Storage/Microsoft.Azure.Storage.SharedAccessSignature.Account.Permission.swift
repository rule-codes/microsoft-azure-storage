extension Microsoft.Azure.Storage.SharedAccessSignature.Account {
    @frozen public enum Permission: String, Hashable, CaseIterable {
        case read = "r"
        case write = "w"
        case delete = "d"
        case deleteVersion = "x"
        case deletePermanently = "y"
        case list = "l"
        case add = "a"
        case create = "c"
        case update = "u"
        case process = "p"
        case tag = "t"
        case filter = "f"
        case setImmutabilityPolicy = "i"
    }
}
