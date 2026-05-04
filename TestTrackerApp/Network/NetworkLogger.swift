import Foundation

protocol NetworkLogger {
    func logRequest(_ request: URLRequest)
    func logResponse(_ response: URLResponse?, data: Data?)
}

final class ConsoleNetworkLogger: NetworkLogger {
    func logRequest(_ request: URLRequest) {
        print("***** 🙏 REQUEST: \(request.httpMethod ?? "") \(request.url?.absoluteString ?? "")")

        if let headers = request.allHTTPHeaderFields {
            print("Headers: \(headers)")
        }

        if let body = request.httpBody,
           let bodyString = String(data: body, encoding: .utf8) {
            print("Body: \(masked(bodyString))")
        }
    }

    func logResponse(_ response: URLResponse?, data: Data?) {
        if let httpResponse = response as? HTTPURLResponse {
            print("***** 🎁 RESPONSE: \(httpResponse.statusCode)")
        } else {
            print("***** 🎁 RESPONSE: non-HTTP response")
        }

        if let data,
           let bodyString = String(data: data, encoding: .utf8) {
            print("Body: \(masked(bodyString))")
        }
    }

    private func masked(_ text: String) -> String {
        text
            .replacingOccurrences(
                of: #"("password"\s*:\s*")[^"]+""#,
                with: #"$1***""#,
                options: .regularExpression
            )
            .replacingOccurrences(
                of: #"("hash"\s*:\s*")[^"]+""#,
                with: #"$1***""#,
                options: .regularExpression
            )
    }
}
