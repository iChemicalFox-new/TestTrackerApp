import Foundation
import Observation

@Observable
@MainActor
final class RootViewModel {
    enum Route {
        case login
        case trackerList
    }

    private let sessionStore: SessionStoring

    var route: Route = .login
    var errorMessage: String?

    convenience init() {
        self.init(sessionStore: KeychainSessionStore())
    }

    init(sessionStore: SessionStoring) {
        self.sessionStore = sessionStore
        checkSession()
    }

    func checkSession() {
        do {
            let hasSession = try sessionStore.getSessionHash() != nil
            route = hasSession ? .trackerList : .login
            errorMessage = nil
        } catch {
            route = .login
            errorMessage = error.localizedDescription
        }
    }

    func handleLoginSuccess() {
        route = .trackerList
        errorMessage = nil
    }

    func logout() {
        do {
            try sessionStore.clearSessionHash()
            route = .login
            errorMessage = nil
        } catch {
            route = .login
            errorMessage = error.localizedDescription
        }
    }
}
