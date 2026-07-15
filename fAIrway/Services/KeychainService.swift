import Foundation
import Security

final class KeychainService {

    static let shared = KeychainService()

    private init() {}

    // MARK: - Constants

    private let service = "com.erikverhagen.fAIrway"
    private let account = "Golf4Watch"

    // MARK: - Save

    func save(
        email: String,
        password: String
    ) {

        delete()

        let credentials = "\(email)\n\(password)"

        guard let data = credentials.data(using: .utf8) else {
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

    // MARK: - Load

    func load() -> (
        email: String,
        password: String
    )? {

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

    // MARK: - Delete

    func delete() {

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
