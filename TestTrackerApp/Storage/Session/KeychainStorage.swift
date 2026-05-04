import Foundation
import Security

final class KeychainStorage {
    private let service: String

    init(service: String = Bundle.main.bundleIdentifier ?? "TestTrackerApp") {
        self.service = service
    }

    func save(_ value: String, account: String) throws {
        let data = Data(value.utf8)

        let query = baseQuery(account: account)

        let attributesToUpdate: [String: Any] = [
            kSecValueData as String: data
        ]

        let updateStatus = SecItemUpdate(
            query as CFDictionary,
            attributesToUpdate as CFDictionary
        )

        switch updateStatus {
        case errSecSuccess:
            return

        case errSecItemNotFound:
            var newItem = query
            newItem[kSecValueData as String] = data
            newItem[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlocked

            let addStatus = SecItemAdd(newItem as CFDictionary, nil)

            guard addStatus == errSecSuccess else {
                throw mapStatus(addStatus)
            }

        default:
            throw mapStatus(updateStatus)
        }
    }

    func read(account: String) throws -> String {
        var query = baseQuery(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(
            query as CFDictionary,
            &result
        )

        switch status {
        case errSecSuccess:
            guard let data = result as? Data,
                  let value = String(data: data, encoding: .utf8) else {
                throw KeychainError.invalidData
            }

            return value

        case errSecItemNotFound:
            throw KeychainError.itemNotFound

        default:
            throw mapStatus(status)
        }
    }

    func delete(account: String) throws {
        let query = baseQuery(account: account)

        let status = SecItemDelete(query as CFDictionary)

        switch status {
        case errSecSuccess, errSecItemNotFound:
            return

        default:
            throw mapStatus(status)
        }
    }

    private func baseQuery(account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    private func mapStatus(_ status: OSStatus) -> KeychainError {
        switch status {
        case errSecItemNotFound:
            return .itemNotFound
        case errSecDuplicateItem:
            return .duplicateItem
        default:
            return .unhandledStatus(status)
        }
    }
}

// MARK: KeychainError

enum KeychainError: LocalizedError {
    case itemNotFound
    case duplicateItem
    case invalidData
    case unhandledStatus(OSStatus)

    var errorDescription: String? {
        switch self {
        case .itemNotFound:
            return "Keychain item not found."
        case .duplicateItem:
            return "Keychain item already exists."
        case .invalidData:
            return "Keychain returned invalid data."
        case .unhandledStatus(let status):
            return "Keychain error. OSStatus: \(status)."
        }
    }
}
