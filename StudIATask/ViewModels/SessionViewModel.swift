import Foundation
import Combine

// MARK: - Enums de navegació

enum OnboardingStep {
    case details
    case availability
    case preferences
}

enum RootViewState {
    case splash
    case loggedOut
    case loggedIn
}

// MARK: - SessionViewModel

final class SessionViewModel: ObservableObject {

    // MARK: - Propietats

    @Published var rootState:      RootViewState  = .splash
    @Published var onboardingStep: OnboardingStep = .details
    @Published var currentUser:    UserEntity?
    @Published var userViewModel   = UserViewModel()
    @Published var isLoading       = false
    @Published var errorMessage:   String?

    private let userRepository = UserRepository.shared
    private var cancellables   = Set<AnyCancellable>()

    // MARK: - Inicialització

    init() { setupBindings() }

    // MARK: - Configuració

    private func setupBindings() {
        userRepository.$user
            .receive(on: DispatchQueue.main)
            .assign(to: &$currentUser)
    }

    // MARK: - Autenticació

    func checkIfUserLoggedIn() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.isLoading = false
            if let user = self?.userRepository.user {
                self?.rootState  = .loggedIn
                self?.currentUser = user
            } else {
                self?.rootState      = .loggedOut
                self?.onboardingStep = .details
            }
        }
    }

    func completeOnboarding() {
        userRepository.loadUser()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.rootState = .loggedIn
        }
    }

    func logout() {
        userRepository.deleteUser()
        rootState      = .loggedOut
        onboardingStep = .details
        currentUser    = nil
    }
}
