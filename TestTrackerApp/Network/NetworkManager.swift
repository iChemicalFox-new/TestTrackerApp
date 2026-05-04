import Foundation

protocol Networking {
    func send(_ request: URLRequest) async throws -> Data
}

final class NetworkManager: Networking {
    private let session: URLSession
    private let logger: NetworkLogger

    init(session: URLSession = .shared, logger: NetworkLogger = ConsoleNetworkLogger()) {
        self.session = session
        self.logger = logger
    }

    func send(_ request: URLRequest) async throws -> Data {
        logger.logRequest(request)

        let (data, response) = try await session.data(for: request)

        logger.logResponse(response, data: data)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            throw NetworkError.httpStatus(httpResponse.statusCode, data)
        }

        return data
    }
}

// MARK: Error

enum NetworkError: LocalizedError {
    case invalidResponse
    case httpStatus(Int, Data)
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from server."

        case .httpStatus(let code, let data):
            let body = String(data: data, encoding: .utf8) ?? "No body"
            return "HTTP error \(code). Body: \(body)"

        case .decoding(let error):
            return "Decoding error: \(error.localizedDescription)"
        }
    }
}

// MARK: Encodable

struct AnyEncodable: Encodable {
    private let encodeClosure: (Encoder) throws -> Void

    init(_ wrapped: Encodable) {
        self.encodeClosure = wrapped.encode
    }

    func encode(to encoder: Encoder) throws {
        try encodeClosure(encoder)
    }
}


