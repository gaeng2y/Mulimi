import AccountDomain

extension MainIcon {
    var systemImage: String {
        switch self {
        case .drop:
            return "drop"
        case .heart:
            return "heart"
        case .cloud:
            return "cloud"
        }
    }
}
