import Foundation

// MARK: - Keychain Helper Protocol
// 定义 Keychain 操作接口，用于依赖注入和测试
protocol KeychainHelperProtocol {
    // MARK: - String Operations
    func saveString(_ string: String, forKey key: String) throws
    func retrieveString(forKey key: String) throws -> String
    func itemExists(forKey key: String) -> Bool
    
    // MARK: - Data Operations
    func saveData(_ data: Data, forKey key: String) throws
    func retrieveData(forKey key: String) throws -> Data?
    func deleteData(forKey key: String) throws
    
    // MARK: - Clear Operations
    func clearAll() throws
}

// MARK: - Keychain Helper Implementation
// 让 KeychainHelper 实现 KeychainHelperProtocol
extension KeychainHelper: KeychainHelperProtocol {}
