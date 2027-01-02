import IETF_RFC_3339

extension Microsoft.Azure.Storage.SharedAccessSignature {
    public struct Account: Sendable, Hashable {
        public var permissions: Set<Permission>
        public var services: Set<Service>
        public var resources: Set<Resource>
        public var terms: Terms

        public init(permissions: Set<Permission>, services: Set<Service>, resources: Set<Resource>, terms: Terms) {
            self.permissions = permissions
            self.services = services
            self.resources = resources
            self.terms = terms
        }
    }
}

extension Microsoft.Azure.Storage.SharedAccessSignature {
    public init(_ grant: Account, by key: Microsoft.Azure.Storage.SharedKey) throws(Error) {
        let lines = try grant.lines(for: key.account)
        try self.init(
            signing: lines,
            as: [(name: "sv", value: Self.version), (name: "ss", value: lines[2]), (name: "srt", value: lines[3]), (name: "sp", value: lines[1])]
                + grant.terms.fields,
            by: key
        )
    }
}

extension Microsoft.Azure.Storage.SharedAccessSignature.Account {
    public func text(for account: String) throws(Microsoft.Azure.Storage.SharedAccessSignature.Error) -> String {
        try Microsoft.Azure.Storage.SharedAccessSignature.text(of: lines(for: account))
    }

    func lines(for account: String) throws(Microsoft.Azure.Storage.SharedAccessSignature.Error) -> [String] {
        guard !permissions.isEmpty else { throw .permissions }
        guard !services.isEmpty else { throw .services }
        guard !resources.isEmpty else { throw .resources }
        guard let expiry = terms.expiry else { throw .expiry }
        return [
            account,
            Permission.allCases.filter(permissions.contains).map(\.rawValue).joined(),
            Service.allCases.filter(services.contains).map(\.rawValue).joined(),
            Resource.allCases.filter(resources.contains).map(\.rawValue).joined(),
            terms.start?.description ?? "",
            expiry.description,
            terms.addresses?.description ?? "",
            terms.transport?.rawValue ?? "",
            Microsoft.Azure.Storage.SharedAccessSignature.version,
            terms.encryptionScope ?? "",
            "",
        ]
    }
}
