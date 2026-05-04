import Foundation
import Observation

@Observable
@MainActor
final class LoginViewModel {
    var login = AppConfig.demoLogin
    var password = AppConfig.demoPassword

    var isLoading = false
    var errorMessage: String?

    private let api: APIManager
    private let onLoginSuccess: () -> Void

    convenience init(onLoginSuccess: @escaping () -> Void) {
        self.init(api: APIManager(), onLoginSuccess: onLoginSuccess)
    }

    init(api: APIManager, onLoginSuccess: @escaping () -> Void) {
        self.api = api
        self.onLoginSuccess = onLoginSuccess
    }

    func loginButtonTapped() async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            try await api.auth(
                login: login.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )

            onLoginSuccess()
        } catch {
            errorMessage = makeUserFriendlyMessage(from: error)
        }
    }

    private func makeUserFriendlyMessage(from error: Error) -> String {
        switch error {
        case APIError.backend:
            return "Wrong login or password."

        case NetworkError.invalidResponse:
            return "Invalid server response. Please try again."

        case NetworkError.httpStatus:
            return "Server error. Please try again later."

        default:
            return error.localizedDescription
        }
    }
}
