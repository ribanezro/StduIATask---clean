import Foundation

enum AppLanguage: String, CaseIterable, Sendable, Equatable, Hashable {
    case ca
    case es
    case en
}

extension AppLanguage {
    static let `default`: AppLanguage = .ca // Idioma per defecte és el català. 
}

extension AppLanguage {
    init(userLanguage: UserEntity.Language) {
        switch userLanguage {
        case .catalan: self = .ca
        case .spanish: self = .es
        case .english: self = .en
        }
    }
}

extension UserEntity.Language {
    init(appLanguage: AppLanguage) {
        switch appLanguage {
        case .ca: self = .catalan
        case .es: self = .spanish
        case .en: self = .english
        }
    }
}
