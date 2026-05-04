import Foundation

final class APIManager {
    private let network: Networking
    private let requestBuilder: NavixyRequestBuilder
    private let sessionStore: SessionStoring
    private let decoder: JSONDecoder

    init(
        network: Networking = NetworkManager(),
        requestBuilder: NavixyRequestBuilder = NavixyRequestBuilder(),
        sessionStore: SessionStoring = KeychainSessionStore()
    ) {
        self.network = network
        self.requestBuilder = requestBuilder
        self.sessionStore = sessionStore

        self.decoder = JSONDecoder()
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    func hasSession() throws -> Bool {
        try sessionStore.getSessionHash() != nil
    }

    func auth(login: String, password: String) async throws {
        let request = try requestBuilder.makeRequest(
            endpoint: .auth,
            body: AuthRequest(login: login, password: password)
        )

        do {
            let data = try await network.send(request)
            try validateAPIResponse(data)

            let response = try decode(AuthResponse.self, from: data)
            try sessionStore.saveSessionHash(response.hash)
        } catch {
            throw mapNetworkErrorIfNeeded(error)
        }
    }

    func clearSession() throws {
        try sessionStore.clearSessionHash()
    }

    func getTrackers() async throws -> [TrackerDTO] {
        guard let hash = try sessionStore.getSessionHash() else {
            throw APIError.notAuthorized
        }

        let request = try requestBuilder.makeRequest(
            endpoint: .trackerList,
            body: TrackerListRequest(hash: hash)
        )

        do {
            let data = try await network.send(request)
            try validateAPIResponse(data)

            let response = try decode(TrackerListResponse.self, from: data)
            return response.list
        } catch {
            throw mapNetworkErrorIfNeeded(error)
        }
    }

    func getStates(for ids: [Int]) async throws -> TrackerStatesResponse {
        guard let hash = try sessionStore.getSessionHash() else {
            throw APIError.notAuthorized
        }

        let body = TrackerStatesRequest(
            hash: hash,
            trackers: ids,
            allowNotExist: true,
            listBlocked: true
        )

        let request = try requestBuilder.makeRequest(
            endpoint: .trackerStates,
            body: body
        )

        do {
            let data = try await network.send(request)
            try validateAPIResponse(data)

            return try decode(TrackerStatesResponse.self, from: data)
        } catch {
            throw mapNetworkErrorIfNeeded(error)
        }
    }

    private func validateAPIResponse(_ data: Data) throws {
        guard let errorResponse = try? decoder.decode(NavixyErrorResponse.self, from: data),
              errorResponse.success == false else {
            return
        }

        throw APIError.backend(
            code: errorResponse.status.code,
            description: errorResponse.status.description
        )
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw NetworkError.decoding(error)
        }
    }

    private func mapNetworkErrorIfNeeded(_ error: Error) -> Error {
        guard case NetworkError.httpStatus(_, let data) = error else {
            return error
        }

        guard let errorResponse = try? decoder.decode(NavixyErrorResponse.self, from: data) else {
            return error
        }

        if isSessionError(code: errorResponse.status.code) {
            return APIError.sessionExpired
        }

        return APIError.backend(
            code: errorResponse.status.code,
            description: errorResponse.status.description
        )
    }

    private func isSessionError(code: Int) -> Bool {
        code == 3 || code == 4
    }
}

// MARK: APIError

enum APIError: LocalizedError {
    case notAuthorized
    case sessionExpired
    case backend(code: Int, description: String)

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "User is not authorized. Session hash is missing."
            
        case .sessionExpired:
            return "Session expired. Please log in again."

        case .backend(let code, let description):
            return "Backend error \(code): \(description)"
        }
    }
}

// MARK: Backend errors parsing

private struct NavixyErrorResponse: Decodable {
    let success: Bool
    let status: NavixyStatus
}

private struct NavixyStatus: Decodable {
    let code: Int
    let description: String
}
