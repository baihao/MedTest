import XCTest
import Combine
@testable import MedTest

@MainActor
final class LoginViewModelTests: XCTestCase {
    
    // MARK: - Properties
    var viewModel: LoginViewModel!
    var mockNetworkService: MockNetworkService!
    var mockKeychainHelper: MockKeychainHelper!
    var cancellables: Set<AnyCancellable>!
    
    // MARK: - Setup & Teardown
    override func setUp() {
        super.setUp()
        
        mockNetworkService = MockNetworkService()
        mockKeychainHelper = MockKeychainHelper()
        cancellables = Set<AnyCancellable>()
        
        viewModel = LoginViewModel(
            networkService: mockNetworkService,
            keychainHelper: mockKeychainHelper
        )
        
        // 重置 mock 状态
        mockNetworkService.reset()
        mockKeychainHelper.reset()
    }
    
    override func tearDown() {
        viewModel = nil
        mockNetworkService = nil
        mockKeychainHelper = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInitWithDefaultDependencies() {
        // Given: 使用默认依赖初始化
        let defaultViewModel = LoginViewModel()
        
        // Then: 验证默认值
        XCTAssertEqual(defaultViewModel.username, "")
        XCTAssertEqual(defaultViewModel.password, "")
        XCTAssertFalse(defaultViewModel.isLoading)
        XCTAssertNil(defaultViewModel.errorMessage)
        XCTAssertFalse(defaultViewModel.isServerHealthy)
        XCTAssertFalse(defaultViewModel.isLoggedIn)
    }
    
    func testInitWithCustomDependencies() {
        // Given: 使用自定义依赖初始化
        let customViewModel = LoginViewModel(
            networkService: mockNetworkService,
            keychainHelper: mockKeychainHelper
        )
        
        // Then: 验证自定义依赖被正确设置
        XCTAssertNotNil(customViewModel)
    }
    
    // MARK: - Server Health Check Tests
    
    func testCheckServerHealthSuccess() async {
        // Given: 服务器健康检查成功
        mockNetworkService.mockHealthResponse = "服务器运行正常"
        mockNetworkService.mockHealthError = nil
        
        // When: 检查服务器健康状态
        await viewModel.checkServerHealth()
        
        // Then: 验证状态变化
        XCTAssertTrue(viewModel.isServerHealthy)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(mockNetworkService.checkHealthCallCount, 1)
    }
    
    func testCheckServerHealthFailure() async {
        // Given: 服务器健康检查失败
        mockNetworkService.mockHealthError = NetworkError.serverError("服务器连接失败")
        
        // When: 检查服务器健康状态
        await viewModel.checkServerHealth()
        
        // Then: 验证状态变化
        XCTAssertFalse(viewModel.isServerHealthy)
        XCTAssertEqual(viewModel.errorMessage, "服务器连接失败: 服务器连接失败")
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(mockNetworkService.checkHealthCallCount, 1)
    }
    
    func testCheckServerHealthNetworkError() async {
        // Given: 网络错误
        mockNetworkService.mockHealthError = NetworkError.networkError(NSError(domain: "test", code: -1009, userInfo: nil))
        
        // When: 检查服务器健康状态
        await viewModel.checkServerHealth()
        
        // Then: 验证状态变化
        XCTAssertFalse(viewModel.isServerHealthy)
        XCTAssertTrue(viewModel.errorMessage?.contains("网络错误") ?? false)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    // MARK: - Login Tests
    
    func testLoginSuccess() async {
        // Given: 登录成功
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = true
        mockNetworkService.mockLoginResponse = TestDataFactory.sampleLoginResponse
        mockNetworkService.mockLoginError = nil
        
        // When: 执行登录
        await viewModel.login()
        
        // Then: 验证登录成功
        XCTAssertTrue(viewModel.isLoggedIn)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(mockNetworkService.loginCallCount, 1)
        XCTAssertEqual(mockKeychainHelper.saveStringCallCount, 2) // username + token
        XCTAssertEqual(mockKeychainHelper.clearAllCallCount, 1) // 先清除旧数据
    }
    
    func testLoginEmptyCredentials() async {
        // Given: 空用户名和密码
        viewModel.username = ""
        viewModel.password = ""
        viewModel.isServerHealthy = true
        
        // When: 执行登录
        await viewModel.login()
        
        // Then: 验证错误处理
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.errorMessage, "请输入用户名和密码")
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(mockNetworkService.loginCallCount, 0)
    }
    
    func testLoginServerNotHealthy() async {
        // Given: 服务器不健康
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = false
        
        // When: 执行登录
        await viewModel.login()
        
        // Then: 验证错误处理
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.errorMessage, "服务器未启动，请检查服务器状态")
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(mockNetworkService.loginCallCount, 0)
    }
    
    func testLoginNetworkError() async {
        // Given: 网络错误
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = true
        mockNetworkService.mockLoginError = NetworkError.networkError(NSError(domain: "test", code: -1009, userInfo: nil))
        
        // When: 执行登录
        await viewModel.login()
        
        // Then: 验证错误处理
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertTrue(viewModel.errorMessage?.contains("网络错误") ?? false)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(mockNetworkService.loginCallCount, 1)
    }
    
    func testLoginServerError() async {
        // Given: 服务器错误
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = true
        mockNetworkService.mockLoginError = NetworkError.serverError("用户名或密码错误")
        
        // When: 执行登录
        await viewModel.login()
        
        // Then: 验证错误处理
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.errorMessage, "用户名或密码错误")
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(mockNetworkService.loginCallCount, 1)
    }
    
    // MARK: - Logout Tests
    
    func testLogoutSuccess() {
        // Given: 已登录状态
        viewModel.isLoggedIn = true
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.errorMessage = "some error"
        
        // When: 执行注销
        viewModel.logout()
        
        // Then: 验证注销成功
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.username, "")
        XCTAssertEqual(viewModel.password, "")
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(mockKeychainHelper.clearAllCallCount, 1)
    }
    
    func testLogoutKeychainError() {
        // Given: Keychain 清除失败
        mockKeychainHelper.mockError = KeychainError.unhandledError(status: -34018)
        
        // When: 执行注销
        viewModel.logout()
        
        // Then: 验证错误处理
        XCTAssertTrue(viewModel.errorMessage?.contains("注销失败") ?? false)
        XCTAssertEqual(mockKeychainHelper.clearAllCallCount, 1)
    }
    
    // MARK: - Check Login Status Tests
    
    func testCheckLoginStatusWithValidCredentials() async {
        // Given: Keychain 中有有效的用户名和 token
        mockKeychainHelper.mockSavedStrings = [
            Constants.Keychain.usernameKey: "testuser",
            Constants.Keychain.tokenKey: "test_token"
        ]
        mockNetworkService.mockTokenValidationResponse = TestDataFactory.sampleTokenValidationResponse
        mockNetworkService.mockTokenValidationError = nil
        
        // When: 检查登录状态
        viewModel = LoginViewModel(
            networkService: mockNetworkService,
            keychainHelper: mockKeychainHelper
        )
        
        // Then: 等待异步验证完成
        let expectation = XCTestExpectation(description: "Token validation completed")
        
        // 等待一小段时间让异步操作完成
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        await fulfillment(of: [expectation], timeout: 1.0)
        
        // 验证状态
        XCTAssertTrue(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.username, "testuser")
        XCTAssertEqual(mockNetworkService.checkTokenCallCount, 1)
    }
    
    func testCheckLoginStatusWithNoCredentials() {
        // Given: Keychain 中没有凭据
        mockKeychainHelper.mockSavedStrings = [:]
        
        // When: 检查登录状态
        viewModel = LoginViewModel(
            networkService: mockNetworkService,
            keychainHelper: mockKeychainHelper
        )
        
        // Then: 验证未登录状态
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertEqual(mockKeychainHelper.itemExistsCallCount, 2) // username + token
    }
    
    func testCheckLoginStatusKeychainError() {
        // Given: Keychain 读取失败
        mockKeychainHelper.mockError = KeychainError.unhandledError(status: -34018)
        
        // When: 检查登录状态
        viewModel = LoginViewModel(
            networkService: mockNetworkService,
            keychainHelper: mockKeychainHelper
        )
        
        // Then: 验证错误处理
        XCTAssertFalse(viewModel.isLoggedIn)
    }
    
    // MARK: - Token Validation Tests
    
    func testValidateTokenSuccess() async {
        // Given: Token 验证成功
        mockNetworkService.mockTokenValidationResponse = TestDataFactory.sampleTokenValidationResponse
        mockNetworkService.mockTokenValidationError = nil
        
        // When: 验证 token
        await viewModel.validateTokenAndSetLoginStatus(username: "testuser", token: "test_token")
        
        // Then: 验证状态设置
        XCTAssertTrue(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.username, "testuser")
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(mockNetworkService.checkTokenCallCount, 1)
    }
    
    func testValidateTokenInvalid() async {
        // Given: Token 无效
        mockNetworkService.mockTokenValidationResponse = TestDataFactory.sampleExpiredTokenValidationResponse
        mockNetworkService.mockTokenValidationError = nil
        
        // When: 验证 token
        await viewModel.validateTokenAndSetLoginStatus(username: "testuser", token: "expired_token")
        
        // Then: 验证数据清除
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.username, "")
        XCTAssertEqual(viewModel.password, "")
        XCTAssertEqual(viewModel.errorMessage, "登录已过期，请重新登录")
        XCTAssertEqual(mockKeychainHelper.clearAllCallCount, 1)
    }
    
    func testValidateTokenNetworkError() async {
        // Given: 网络错误
        mockNetworkService.mockTokenValidationError = NetworkError.networkError(NSError(domain: "test", code: -1009, userInfo: nil))
        
        // When: 验证 token
        await viewModel.validateTokenAndSetLoginStatus(username: "testuser", token: "test_token")
        
        // Then: 验证错误处理
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.username, "")
        XCTAssertEqual(viewModel.password, "")
        XCTAssertEqual(viewModel.errorMessage, "登录验证失败，请重新登录")
        XCTAssertEqual(mockKeychainHelper.clearAllCallCount, 1)
    }
    
    // MARK: - Computed Properties Tests
    
    func testIsFormValid() {
        // Given: 空表单
        viewModel.username = ""
        viewModel.password = ""
        viewModel.isServerHealthy = false
        
        // Then: 验证表单无效
        XCTAssertFalse(viewModel.isFormValid)
        
        // Given: 部分填写
        viewModel.username = "testuser"
        viewModel.password = ""
        viewModel.isServerHealthy = false
        
        // Then: 验证表单无效
        XCTAssertFalse(viewModel.isFormValid)
        
        // Given: 完整填写但服务器不健康
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = false
        
        // Then: 验证表单无效
        XCTAssertFalse(viewModel.isFormValid)
        
        // Given: 完整填写且服务器健康
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = true
        
        // Then: 验证表单有效
        XCTAssertTrue(viewModel.isFormValid)
    }
    
    func testLoginButtonTitle() {
        // Given: 未加载状态
        viewModel.isLoading = false
        
        // Then: 验证按钮标题
        XCTAssertEqual(viewModel.loginButtonTitle, "登录")
        
        // Given: 加载状态
        viewModel.isLoading = true
        
        // Then: 验证按钮标题
        XCTAssertEqual(viewModel.loginButtonTitle, "登录中...")
    }
    
    func testLoginButtonEnabled() {
        // Given: 表单无效
        viewModel.username = ""
        viewModel.password = ""
        viewModel.isServerHealthy = false
        viewModel.isLoading = false
        
        // Then: 验证按钮禁用
        XCTAssertFalse(viewModel.loginButtonEnabled)
        
        // Given: 表单有效但正在加载
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = true
        viewModel.isLoading = true
        
        // Then: 验证按钮禁用
        XCTAssertFalse(viewModel.loginButtonEnabled)
        
        // Given: 表单有效且未加载
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = true
        viewModel.isLoading = false
        
        // Then: 验证按钮启用
        XCTAssertTrue(viewModel.loginButtonEnabled)
    }
    
    // MARK: - Integration Tests
    
    func testFullLoginFlow() async {
        // Given: 完整的登录流程
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = true
        mockNetworkService.mockLoginResponse = TestDataFactory.sampleLoginResponse
        mockNetworkService.mockLoginError = nil
        
        // When: 执行登录
        await viewModel.login()
        
        // Then: 验证完整流程
        XCTAssertTrue(viewModel.isLoggedIn)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(mockNetworkService.loginCallCount, 1)
        XCTAssertEqual(mockKeychainHelper.clearAllCallCount, 1)
        XCTAssertEqual(mockKeychainHelper.saveStringCallCount, 2)
    }
    
    func testTokenExpirationFlow() async {
        // Given: Token 过期
        mockKeychainHelper.mockSavedStrings = [
            Constants.Keychain.usernameKey: "testuser",
            Constants.Keychain.tokenKey: "expired_token"
        ]
        mockNetworkService.mockTokenValidationResponse = TestDataFactory.sampleExpiredTokenValidationResponse
        mockNetworkService.mockTokenValidationError = nil
        
        // When: 检查登录状态
        viewModel = LoginViewModel(
            networkService: mockNetworkService,
            keychainHelper: mockKeychainHelper
        )
        
        // Then: 等待异步验证完成
        let expectation = XCTestExpectation(description: "Token validation completed")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        await fulfillment(of: [expectation], timeout: 1.0)
        
        // 验证过期处理
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.errorMessage, "登录已过期，请重新登录")
        XCTAssertEqual(mockKeychainHelper.clearAllCallCount, 1)
    }
    
    func testErrorRecoveryFlow() async {
        // Given: 网络错误
        viewModel.username = "testuser"
        viewModel.password = "testpass"
        viewModel.isServerHealthy = true
        mockNetworkService.mockLoginError = NetworkError.serverError("服务器错误")
        
        // When: 执行登录
        await viewModel.login()
        
        // Then: 验证错误恢复
        XCTAssertFalse(viewModel.isLoggedIn)
        XCTAssertEqual(viewModel.errorMessage, "服务器错误")
        XCTAssertFalse(viewModel.isLoading)
        
        // Given: 错误恢复后重试
        mockNetworkService.mockLoginError = nil
        mockNetworkService.mockLoginResponse = TestDataFactory.sampleLoginResponse
        
        // When: 再次登录
        await viewModel.login()
        
        // Then: 验证成功恢复
        XCTAssertTrue(viewModel.isLoggedIn)
        XCTAssertNil(viewModel.errorMessage)
    }
}
