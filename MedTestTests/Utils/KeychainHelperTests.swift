import XCTest
@testable import MedTest

final class KeychainHelperTests: XCTestCase {
    
    var keychainHelper: KeychainHelper!
    
    override func setUp() {
        super.setUp()
        keychainHelper = KeychainHelper.shared
        
        // 测试前清空 Keychain 中的测试数据
        try? keychainHelper.clearAll()
    }
    
    override func tearDown() {
        // 测试完成后清理所有测试数据
        try? keychainHelper.clearAll()
        super.tearDown()
    }
    
    // MARK: - 基本 CRUD 操作测试
    
    func testSaveAndRetrieveData() throws {
        // Given
        let testKey = "test_data_key_\(UUID().uuidString)"
        let testString = "test_data_value_\(UUID().uuidString)"
        let testData = testString.data(using: .utf8)!
        
        // When
        try keychainHelper.save(testData, forKey: testKey)
        
        // Then
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey))
        let retrievedData = try keychainHelper.retrieve(forKey: testKey)
        XCTAssertEqual(retrievedData, testData)
        
        // Cleanup
        try keychainHelper.delete(forKey: testKey)
    }
    
    func testSaveAndRetrieveString() throws {
        // Given
        let testKey = "test_string_key_\(UUID().uuidString)"
        let testString = "test_string_value_\(UUID().uuidString)"
        
        // When
        try keychainHelper.saveString(testString, forKey: testKey)
        
        // Then
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey))
        let retrievedString = try keychainHelper.retrieveString(forKey: testKey)
        XCTAssertEqual(retrievedString, testString)
        
        // Cleanup
        try keychainHelper.delete(forKey: testKey)
    }
    
    func testDeleteForKey() throws {
        // Given
        let testKey = "test_delete_key_\(UUID().uuidString)"
        let testString = "test_delete_value_\(UUID().uuidString)"
        try keychainHelper.saveString(testString, forKey: testKey)
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey))
        
        // When
        try keychainHelper.delete(forKey: testKey)
        
        // Then
        XCTAssertFalse(keychainHelper.itemExists(forKey: testKey))
    }
    
    func testItemExists() throws {
        // Given
        let testKey = "test_exists_key_\(UUID().uuidString)"
        let testString = "test_exists_value_\(UUID().uuidString)"
        
        // When - 不存在时
        XCTAssertFalse(keychainHelper.itemExists(forKey: testKey))
        
        // When - 保存后
        try keychainHelper.saveString(testString, forKey: testKey)
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey))
        
        // Cleanup
        try keychainHelper.delete(forKey: testKey)
    }
    
    // MARK: - 错误处理测试
    
    func testRetrieveNonExistentKey() {
        // Given
        let nonExistentKey = "non_existent_key_\(UUID().uuidString)"
        
        // When & Then
        XCTAssertThrowsError(try keychainHelper.retrieve(forKey: nonExistentKey))
        XCTAssertThrowsError(try keychainHelper.retrieveString(forKey: nonExistentKey))
    }
    
    func testDeleteNonExistentKey() {
        // Given
        let nonExistentKey = "non_existent_delete_key_\(UUID().uuidString)"
        
        // When & Then - 删除不存在的键值不应该抛出错误
        XCTAssertNoThrow(try keychainHelper.delete(forKey: nonExistentKey))
    }
    
    // MARK: - 批量操作测试
    
    func testClearAll() throws {
        // Given
        let testKey1 = "test_clear_key1_\(UUID().uuidString)"
        let testKey2 = "test_clear_key2_\(UUID().uuidString)"
        let testString1 = "test_clear_value1_\(UUID().uuidString)"
        let testString2 = "test_clear_value2_\(UUID().uuidString)"
        
        try keychainHelper.saveString(testString1, forKey: testKey1)
        try keychainHelper.saveString(testString2, forKey: testKey2)
        
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey1))
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey2))
        
        // When
        try keychainHelper.clearAll()
        
        // Then
        XCTAssertFalse(keychainHelper.itemExists(forKey: testKey1))
        XCTAssertFalse(keychainHelper.itemExists(forKey: testKey2))
    }
    
    func testMultipleOperations() throws {
        // Given
        let testKey1 = "test_multi_key1_\(UUID().uuidString)"
        let testKey2 = "test_multi_key2_\(UUID().uuidString)"
        let testKey3 = "test_multi_key3_\(UUID().uuidString)"
        let testString1 = "test_multi_value1_\(UUID().uuidString)"
        let testString2 = "test_multi_value2_\(UUID().uuidString)"
        let testData3 = "test_multi_data3_\(UUID().uuidString)".data(using: .utf8)!
        
        // When - 执行多个操作
        try keychainHelper.saveString(testString1, forKey: testKey1)
        try keychainHelper.saveString(testString2, forKey: testKey2)
        try keychainHelper.save(testData3, forKey: testKey3)
        
        // Then - 验证所有操作都成功
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey1))
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey2))
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey3))
        
        XCTAssertEqual(try keychainHelper.retrieveString(forKey: testKey1), testString1)
        XCTAssertEqual(try keychainHelper.retrieveString(forKey: testKey2), testString2)
        XCTAssertEqual(try keychainHelper.retrieve(forKey: testKey3), testData3)
        
        // Cleanup
        try keychainHelper.delete(forKey: testKey1)
        try keychainHelper.delete(forKey: testKey2)
        try keychainHelper.delete(forKey: testKey3)
    }
    
    // MARK: - 边界条件测试
    
    func testEmptyString() throws {
        // Given
        let testKey = "test_empty_string_key_\(UUID().uuidString)"
        let emptyString = ""
        
        // When
        try keychainHelper.saveString(emptyString, forKey: testKey)
        
        // Then
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey))
        let retrievedString = try keychainHelper.retrieveString(forKey: testKey)
        XCTAssertEqual(retrievedString, emptyString)
        
        // Cleanup
        try keychainHelper.delete(forKey: testKey)
    }
    
    func testEmptyData() throws {
        // Given
        let testKey = "test_empty_data_key_\(UUID().uuidString)"
        let emptyData = Data()
        
        // When
        try keychainHelper.save(emptyData, forKey: testKey)
        
        // Then
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey))
        let retrievedData = try keychainHelper.retrieve(forKey: testKey)
        XCTAssertEqual(retrievedData, emptyData)
        
        // Cleanup
        try keychainHelper.delete(forKey: testKey)
    }
    
    func testSpecialCharacters() throws {
        // Given
        let testKey = "test_special_chars_key_\(UUID().uuidString)"
        let specialString = "!@#$%^&*()_+-=[]{}|;':\",./<>?`~"
        
        // When
        try keychainHelper.saveString(specialString, forKey: testKey)
        
        // Then
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey))
        let retrievedString = try keychainHelper.retrieveString(forKey: testKey)
        XCTAssertEqual(retrievedString, specialString)
        
        // Cleanup
        try keychainHelper.delete(forKey: testKey)
    }
    
    func testUnicodeCharacters() throws {
        // Given
        let testKey = "test_unicode_key_\(UUID().uuidString)"
        let unicodeString = "测试中文 🚀 🌟 💻 特殊符号"
        
        // When
        try keychainHelper.saveString(unicodeString, forKey: testKey)
        
        // Then
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey))
        let retrievedString = try keychainHelper.retrieveString(forKey: testKey)
        XCTAssertEqual(retrievedString, unicodeString)
        
        // Cleanup
        try keychainHelper.delete(forKey: testKey)
    }
    
    func testLongString() throws {
        // Given
        let testKey = "test_long_string_key_\(UUID().uuidString)"
        let longString = String(repeating: "这是一个很长的测试字符串，用来测试 Keychain 对长文本的处理能力。", count: 100)
        
        // When
        try keychainHelper.saveString(longString, forKey: testKey)
        
        // Then
        XCTAssertTrue(keychainHelper.itemExists(forKey: testKey))
        let retrievedString = try keychainHelper.retrieveString(forKey: testKey)
        XCTAssertEqual(retrievedString, longString)
        
        // Cleanup
        try keychainHelper.delete(forKey: testKey)
    }
    
    // MARK: - 性能测试
    
    func testPerformanceForMultipleOperations() {
        measure {
            // 测试多个 Keychain 操作的性能
            let testKey = "perf_test_key_\(UUID().uuidString)"
            let testString = "perf_test_value_\(UUID().uuidString)"
            
            do {
                try keychainHelper.saveString(testString, forKey: testKey)
                _ = try keychainHelper.retrieveString(forKey: testKey)
                try keychainHelper.delete(forKey: testKey)
            } catch {
                XCTFail("Performance test failed: \(error)")
            }
        }
    }
}
