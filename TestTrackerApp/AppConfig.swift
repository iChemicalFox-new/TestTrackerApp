import Foundation

enum AppConfig {
    static var navixyBaseURL: URL {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "NavixyBaseURL") as? String,
              let url = URL(string: value) else {
            fatalError("Missing or invalid NavixyBaseURL in Info.plist")
        }

        return url
    }

    static var demoLogin: String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "NavixyDemoLogin") as? String,
              !value.isEmpty else {
            fatalError("Missing NavixyDemoLogin in Info.plist")
        }

        return value
    }

    static var demoPassword: String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "NavixyDemoPassword") as? String,
              !value.isEmpty else {
            fatalError("Missing NavixyDemoPassword in Info.plist")
        }

        return value
    }
}
