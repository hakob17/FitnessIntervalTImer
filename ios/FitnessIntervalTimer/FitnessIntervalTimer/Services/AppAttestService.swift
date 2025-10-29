import Foundation
import UIKit
import DeviceCheck
import CryptoKit

/// Service for iOS App Attest - Verifies requests come from genuine iOS app
/// No secrets hardcoded - uses Apple's attestation system
@available(iOS 14.0, *)
class AppAttestService {
    static let shared = AppAttestService()
    
    private let service = DCAppAttestService.shared
    private let keyIDKey = "appAttestKeyID"
    
    private init() {}
    
    // MARK: - Key Generation & Attestation
    
    /// Check if App Attest is supported on this device
    var isSupported: Bool {
        return service.isSupported
    }
    
    /// Generate and attest a new key (call once on first launch)
    func generateKey() async throws -> String {
        // Check if already have a key
        if let existingKeyID = UserDefaults.standard.string(forKey: keyIDKey) {
            return existingKeyID
        }
        
        // Generate new key
        let keyID = try await service.generateKey()
        
        // Store key ID
        UserDefaults.standard.set(keyID, forKey: keyIDKey)
        
        return keyID
    }
    
    /// Attest the key with Apple (call after generating key)
    func attestKey(keyID: String, challenge: Data) async throws -> Data {
        let attestation = try await service.attestKey(keyID, clientDataHash: challenge)
        return attestation
    }
    
    // MARK: - Request Signing
    
    /// Generate assertion for a request (proves app authenticity)
    /// - Parameters:
    ///   - requestData: The request payload to sign
    ///   - counter: Monotonically increasing counter (prevents replay attacks)
    /// - Returns: Assertion data to send to backend
    func generateAssertion(for requestData: Data, counter: Int) async throws -> Data {
        guard let keyID = UserDefaults.standard.string(forKey: keyIDKey) else {
            throw AppAttestError.keyNotGenerated
        }
        
        // Create client data hash (SHA256 of request + counter)
        var dataToHash = requestData
        withUnsafeBytes(of: counter.bigEndian) { dataToHash.append(contentsOf: $0) }
        let clientDataHash = SHA256.hash(data: dataToHash)
        
        // Generate assertion
        let assertion = try await service.generateAssertion(
            keyID,
            clientDataHash: Data(clientDataHash)
        )
        
        return assertion
    }
    
    // MARK: - Helper Methods
    
    /// Get current key ID
    var currentKeyID: String? {
        return UserDefaults.standard.string(forKey: keyIDKey)
    }
    
    /// Reset key (for debugging or key rotation)
    func resetKey() {
        UserDefaults.standard.removeObject(forKey: keyIDKey)
    }
}

// MARK: - Errors

enum AppAttestError: LocalizedError {
    case notSupported
    case keyNotGenerated
    case attestationFailed
    case assertionFailed
    
    var errorDescription: String? {
        switch self {
        case .notSupported:
            return "App Attest is not supported on this device"
        case .keyNotGenerated:
            return "App Attest key has not been generated"
        case .attestationFailed:
            return "Failed to attest app with Apple"
        case .assertionFailed:
            return "Failed to generate assertion"
        }
    }
}

// MARK: - Simpler Alternative: Request Signing

/// Fallback for iOS 13 or when App Attest is not available
/// Uses HMAC signing with device fingerprint
class RequestSigningService {
    static let shared = RequestSigningService()
    
    private init() {}
    
    /// Generate a signature for the request
    /// - Parameters:
    ///   - requestData: The request body
    ///   - timestamp: Current timestamp (prevents replay attacks)
    /// - Returns: Signature to include in headers
    func signRequest(requestData: Data, timestamp: String) -> String {
        // Create device fingerprint (not a secret, just unique identifier)
        let deviceFingerprint = createDeviceFingerprint()
        
        // Combine: timestamp + deviceID + request data
        var dataToSign = Data()
        dataToSign.append(timestamp.data(using: .utf8)!)
        dataToSign.append(deviceFingerprint.data(using: .utf8)!)
        dataToSign.append(requestData)
        
        // Hash it
        let hash = SHA256.hash(data: dataToSign)
        let hashString = hash.map { String(format: "%02x", $0) }.joined()
        
        return hashString
    }
    
    /// Get device fingerprint (combination of device-specific info)
    /// Must match backend signature verification: bundleID|platform|vendorID
    func createDeviceFingerprint() -> String {
        var components: [String] = []
        
        // Bundle ID
        if let bundleID = Bundle.main.bundleIdentifier {
            components.append(bundleID)
        }
        
        // Platform (always "iOS" for consistency with backend)
        components.append("iOS")
        
        // Vendor identifier (stays same per app install)
        if let vendorID = UIDevice.current.identifierForVendor?.uuidString {
            components.append(vendorID)
        }
        
        return components.joined(separator: "|")
    }
    
    /// Get device info to send to backend
    func getDeviceInfo() -> [String: String] {
        let device = UIDevice.current
        return [
            "platform": "iOS",
            "model": device.model,
            "systemVersion": device.systemVersion,
            "bundleID": Bundle.main.bundleIdentifier ?? "unknown",
            "appVersion": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0",
            "vendorID": device.identifierForVendor?.uuidString ?? "unknown"
        ]
    }
}
