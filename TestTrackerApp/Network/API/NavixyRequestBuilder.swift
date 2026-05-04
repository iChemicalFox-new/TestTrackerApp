import Foundation

struct NavixyRequestBuilder {
    private let baseURL: URL

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
    }()

    init(baseURL: URL = AppConfig.navixyBaseURL) {
        self.baseURL = baseURL
    }

    func makeRequest(endpoint: APIEndpoint, body: Encodable? = nil) throws -> URLRequest {
        let url = baseURL.appendingPathComponent(endpoint.path)

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let body {
            request.httpBody = try encoder.encode(AnyEncodable(body))
        }

        return request
    }
}

// MARK: APIEndpoint

enum APIEndpoint {
    case auth
    case trackerList
    case trackerStates

    var path: String {
        switch self {
        case .auth:
            return "user/auth"
        case .trackerList:
            return "tracker/list"
        case .trackerStates:
            return "tracker/get_states"
        }
    }
}
