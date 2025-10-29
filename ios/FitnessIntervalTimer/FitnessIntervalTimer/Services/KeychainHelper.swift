import Security
import Foundation

/// Helper class for secure storage in iOS Keychain
/// Use this to store sensitive data like API keys
class KeychainHelper {
    static let shared = KeychainHelper()
    
    private init() {}
    
    /// Save a string value to the Keychain
    /// - Parameters:
    ///   - key: Unique identifier for the item
    ///   - value: String value to store
    /// - Returns: True if successful, false otherwise
    func save(key: String, value: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlocked
        ]
        
        // Delete any existing item
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    /// Load a string value from the Keychain
    /// - Parameter key: Unique identifier for the item
    /// - Returns: Stored string value, or nil if not found
    func load(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return string
    }
    
    /// Delete an item from the Keychain
    /// - Parameter key: Unique identifier for the item
    /// - Returns: True if successful, false otherwise
    func delete(key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
    
    /// Check if a key exists in the Keychain
    /// - Parameter key: Unique identifier for the item
    /// - Returns: True if key exists, false otherwise
    func exists(key: String) -> Bool {
        return load(key: key) != nil
    }
}
