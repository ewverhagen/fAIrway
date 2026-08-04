import Foundation
import Security

final class KeychainService {

    static let shared = KeychainService()

    private init() {}

    // MARK: - Constants

    private let service = "com.erikverhagen.fAIrway"

    private enum Account {

        static let golf4Watch = "Golf4Watch"
        static let openAIAPIKey = "OpenAIAPIKey"

    }

    // MARK: - Golf4Watch Credentials

    func save(
        email: String,
        password: String
    ) {

        saveString(
            "\(email)\n\(password)",
            account: Account.golf4Watch
        )

    }

    func load() -> (
        email: String,
        password: String
    )? {

        guard let string = loadString(
            account: Account.golf4Watch
        ) else {

            return nil

        }

        let parts = string.components(
            separatedBy: "\n"
        )

        guard parts.count == 2 else {

            return nil

        }

        return (

            email: parts[0],

            password: parts[1]

        )

    }

    func delete() {

        delete(
            account: Account.golf4Watch
        )

    }

    // MARK: - OpenAI API Key

    func saveAPIKey(
        _ apiKey: String
    ) {

        saveString(
            apiKey,
            account: Account.openAIAPIKey
        )

    }

    func loadAPIKey() -> String? {

        loadString(
            account: Account.openAIAPIKey
        )

    }

    func deleteAPIKey() {

        delete(
            account: Account.openAIAPIKey
        )

    }

    // MARK: - Generic Storage

    private func saveString(
        _ string: String,
        account: String
    ) {

        delete(
            account: account
        )

        guard let data = string.data(using: .utf8) else {
            return
        }

        let query: [String: Any] = [

            kSecClass as String:
                kSecClassGenericPassword,

            kSecAttrService as String:
                service,

            kSecAttrAccount as String:
                account,

            kSecValueData as String:
                data

        ]

        SecItemAdd(
            query as CFDictionary,
            nil
        )

    }

    private func loadString(
        account: String
    ) -> String? {

        let query: [String: Any] = [

            kSecClass as String:
                kSecClassGenericPassword,

            kSecAttrService as String:
                service,

            kSecAttrAccount as String:
                account,

            kSecReturnData as String:
                true,

            kSecMatchLimit as String:
                kSecMatchLimitOne

        ]

        var result: AnyObject?

        let status = SecItemCopyMatching(
            query as CFDictionary,
            &result
        )

        guard
            status == errSecSuccess,
            let data = result as? Data,
            let string = String(
                data: data,
                encoding: .utf8
            )
        else {

            return nil

        }

        return string

    }

    private func delete(
        account: String
    ) {

        let query: [String: Any] = [

            kSecClass as String:
                kSecClassGenericPassword,

            kSecAttrService as String:
                service,

            kSecAttrAccount as String:
                account

        ]

        SecItemDelete(
            query as CFDictionary
        )

    }

}

