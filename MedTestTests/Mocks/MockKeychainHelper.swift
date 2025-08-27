import Foundation
@testable import MedTest

class MockKeychainHelper: KeychainHelperProtocol {
    var mockToken: String? {
        didSet {
            if let token = mockToken {
                mockSavedStrings[Constants.Keychain.tokenKey] = token
            } else {
                mockSavedStrings.removeValue(forKey: Constants.Keychain.tokenKey)
            }
        }
    }
    var mockError: Error?
    var mockSavedStrings: [String: String] = [:]
    
    // 记录方法调用次数
    var retrieveStringCallCount = 0
    var clearAllCallCount = 0
    var saveStringCallCount = 0
    var itemExistsCallCount = 0
    
    func retrieveString(forKey key: String) throws -> String {
        retrieveStringCallCount += 1
        
        if let error = mockError {
            throw error
        }
        
        guard let value = mockSavedStrings[key] else {
            throw KeychainError.unhandledError(status: errSecItemNotFound)
        }
        
        return value
    }
    
    func clearAll() throws {
        clearAllCallCount += 1
        
        if let error = mockError {
            throw error
        }
        
        // 清除 mock 数据
        mockToken = nil
        mockSavedStrings.removeAll()
    }
    
    // 重置 Mock 状态
    func reset() {
        mockToken = nil
        mockError = nil
        mockSavedStrings.removeAll()
        
        retrieveStringCallCount = 0
        clearAllCallCount = 0
        saveStringCallCount = 0
        itemExistsCallCount = 0
    }
    
    // MARK: - String Operations
    func saveString(_ string: String, forKey key: String) throws {
        saveStringCallCount += 1
        
        if let error = mockError {
            throw error
        }
        mockSavedStrings[key] = string
    }
    
    func itemExists(forKey key: String) -> Bool {
        itemExistsCallCount += 1
        return mockSavedStrings[key] != nil
    }
    
    // MARK: - Data Operations
    func saveData(_ data: Data, forKey key: String) throws {
        // 这个方法在 WorkspaceListViewModel 中不会用到，但需要实现协议
        if let error = mockError {
            throw error
        }
    }
    
    func retrieveData(forKey key: String) throws -> Data? {
        // 这个方法在 WorkspaceListViewModel 中不会用到，但需要实现协议
        if let error = mockError {
            throw error
        }
        return nil
    }
    
    func deleteData(forKey key: String) throws {
        // 这个方法在 WorkspaceListViewModel 中不会用到，但需要实现协议
        if let error = mockError {
            throw error
        }
    }
}
