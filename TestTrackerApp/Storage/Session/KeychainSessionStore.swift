import Foundation

protocol SessionStoring: AnyObject {
    func getSessionHash() throws -> String?
    func saveSessionHash(_ hash: String) throws
    func clearSessionHash() throws
}

final class KeychainSessionStore: SessionStoring {
    private let storage: KeychainStorage
    private let account = "navixy_session_hash"

    init(storage: KeychainStorage = KeychainStorage()) {
        self.storage = storage
    }

    func getSessionHash() throws -> String? {
        do {
            return try storage.read(account: account)
        } catch KeychainError.itemNotFound {
            return nil
        }
    }

    func saveSessionHash(_ hash: String) throws {
        try storage.save(hash, account: account)
    }

    func clearSessionHash() throws {
        try storage.delete(account: account)
    }
}
