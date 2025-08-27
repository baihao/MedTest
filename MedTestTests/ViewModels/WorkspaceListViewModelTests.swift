import XCTest
import Combine
@testable import MedTest

@MainActor
final class WorkspaceListViewModelTests: XCTestCase {
    
    var viewModel: WorkspaceListViewModel!
    var mockNetworkService: MockNetworkService!
    var mockKeychainHelper: MockKeychainHelper!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()

        // 清除keychain中的数据
        do {
            try KeychainHelper.shared.clearAll()
        } catch {
            print("清除keychain数据失败: \(error)")
        }
        
        mockNetworkService = MockNetworkService()
        mockKeychainHelper = MockKeychainHelper()
        cancellables = Set<AnyCancellable>()
        
        viewModel = WorkspaceListViewModel(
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
    
    // MARK: - 初始状态测试
    
    func testInitialState() {
        // Given & When: 初始状态
        // Then: 验证初始状态
        XCTAssertEqual(viewModel.workspaces.count, 0)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isRefreshing)
        XCTAssertFalse(viewModel.hasWorkspaces)
        XCTAssertEqual(viewModel.workspaceCount, 0)
    }
    
    // MARK: - 加载工作空间测试
    
    func testLoadWorkspacesSuccess() async {
        // Given: Mock 成功响应
        let sampleWorkspaces = TestDataFactory.sampleWorkspaces
        mockNetworkService.mockWorkspaces = sampleWorkspaces
        mockKeychainHelper.mockToken = "valid_token"
        
        // 为每个工作空间设置不同的报告数量
        mockNetworkService.mockReportCounts = [
            1: 3,  // 工作空间1 有3个报告
            2: 7,  // 工作空间2 有7个报告
            3: 0   // 工作空间3 有0个报告
        ]
        
        mockNetworkService.mockError = nil
        mockNetworkService.mockReportCountErrors = [:]
        
        // When: 加载工作空间
        await viewModel.loadWorkspaces()
        
        // Then: 验证状态变化
        XCTAssertEqual(viewModel.workspaces.count, 3)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.hasWorkspaces)
        XCTAssertEqual(viewModel.workspaceCount, 3)
        
        // 验证网络服务调用
        XCTAssertEqual(mockNetworkService.getWorkspacesCallCount, 1)
        XCTAssertEqual(mockNetworkService.getLabReportCountCallCount, 3)
        
        // 验证每个工作空间的报告数量
        XCTAssertEqual(viewModel.workspaces[0].reportCount, 3)
        XCTAssertEqual(viewModel.workspaces[1].reportCount, 7)
        XCTAssertEqual(viewModel.workspaces[2].reportCount, 0)
    }
    
    func testLoadWorkspacesNetworkError() async {
        // Given: Mock 网络错误
        mockNetworkService.mockError = TestDataFactory.networkError
        mockKeychainHelper.mockToken = "valid_token"
        
        // When: 加载工作空间
        await viewModel.loadWorkspaces()
        
        // Then: 验证错误处理
        XCTAssertEqual(viewModel.workspaces.count, 0)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.errorMessage, NetworkError.serverError("服务器错误").localizedDescription)
        XCTAssertFalse(viewModel.hasWorkspaces)
    }
    
    func testLoadWorkspacesNoToken() async {
        // Given: 没有 token
        mockKeychainHelper.mockToken = nil
        
        // When: 加载工作空间
        await viewModel.loadWorkspaces()
        
        // Then: 验证错误处理
        XCTAssertEqual(viewModel.errorMessage, "未找到登录令牌")
        XCTAssertEqual(mockNetworkService.getWorkspacesCallCount, 0)
    }
    
    func testLoadWorkspacesPartialFailure() async {
        // Given: 部分工作空间获取失败
        let sampleWorkspaces = TestDataFactory.sampleWorkspaces
        mockNetworkService.mockWorkspaces = sampleWorkspaces
        mockKeychainHelper.mockToken = "valid_token"
        
        // 为每个工作空间设置不同的报告数量
        mockNetworkService.mockReportCounts = [
            1: 3,  // 成功
            2: 7,  // 成功
            3: 0   // 将失败
        ]
        
        // 模拟第三个调用失败
        mockNetworkService.mockReportCountErrors = [
            3: TestDataFactory.networkError
        ]
        
        // When: 加载工作空间
        await viewModel.loadWorkspaces()
        
        // Then: 验证部分成功处理
        XCTAssertEqual(viewModel.workspaces.count, 3)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        
        // 验证报告数量
        XCTAssertEqual(viewModel.workspaces[0].reportCount, 3)
        XCTAssertEqual(viewModel.workspaces[1].reportCount, 7)
        XCTAssertEqual(viewModel.workspaces[2].reportCount, 0) // 失败默认为0
    }
    
    // MARK: - 创建工作空间测试
    
    func testCreateWorkspaceSuccess() async {
        // Given: Mock 创建成功
        let createResponse = TestDataFactory.sampleCreateResponse
        mockNetworkService.mockCreateResponse = createResponse
        mockKeychainHelper.mockToken = "valid_token"
        
        // When: 创建工作空间
        let result = await viewModel.createWorkspace(name: "新工作空间")
        
        // Then: 验证结果
        XCTAssertTrue(result)
        XCTAssertEqual(viewModel.workspaces.count, 1)
        XCTAssertEqual(viewModel.workspaces.first?.name, "新工作空间")
        XCTAssertEqual(viewModel.workspaces.first?.id, 999)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        
        // 验证网络服务调用
        XCTAssertEqual(mockNetworkService.createWorkspaceCallCount, 1)
    }
    
    func testCreateWorkspaceEmptyName() async {
        // Given: 空名称
        // When: 创建工作空间
        mockKeychainHelper.mockToken = "valid_token"
        let result = await viewModel.createWorkspace(name: "   ")
        
        // Then: 验证验证逻辑
        XCTAssertFalse(result)
        XCTAssertEqual(viewModel.errorMessage, "工作空间名称不能为空")
        XCTAssertEqual(viewModel.workspaces.count, 0)
        XCTAssertEqual(mockNetworkService.createWorkspaceCallCount, 0)
    }
    
    func testCreateWorkspaceNetworkError() async {
        // Given: Mock 网络错误
        mockNetworkService.mockError = TestDataFactory.networkError
        mockKeychainHelper.mockToken = "valid_token"
        
        // When: 创建工作空间
        let result = await viewModel.createWorkspace(name: "新工作空间")
        
        // Then: 验证错误处理
        XCTAssertFalse(result)
        XCTAssertEqual(viewModel.errorMessage, "服务器错误")
        XCTAssertEqual(viewModel.workspaces.count, 0)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    func testCreateWorkspaceNoToken() async {
        // Given: 没有 token
        mockKeychainHelper.mockToken = nil
        
        // When: 创建工作空间
        let result = await viewModel.createWorkspace(name: "新工作空间")
        
        // Then: 验证错误处理
        XCTAssertFalse(result)
        XCTAssertEqual(viewModel.errorMessage, "未找到登录令牌")
        XCTAssertEqual(mockNetworkService.createWorkspaceCallCount, 0)
    }
    
    // MARK: - 删除工作空间测试
    
    func testDeleteWorkspaceSuccess() async {
        // Given: 有工作空间数据
        let sampleWorkspaces = TestDataFactory.sampleWorkspaces
        viewModel.workspaces = sampleWorkspaces
        mockKeychainHelper.mockToken = "valid_token"
        
        // When: 删除第一个工作空间
        let indexSet = IndexSet(integer: 0)
        await viewModel.deleteWorkspace(at: indexSet)
        
        // Then: 验证删除结果
        XCTAssertEqual(viewModel.workspaces.count, 2)
        XCTAssertEqual(viewModel.workspaces.first?.name, "工作空间2")
        XCTAssertEqual(mockNetworkService.deleteWorkspaceCallCount, 1)
    }
    
    func testDeleteWorkspaceNetworkError() async {
        // Given: 有工作空间数据，但删除失败
        let sampleWorkspaces = TestDataFactory.sampleWorkspaces
        viewModel.workspaces = sampleWorkspaces
        mockKeychainHelper.mockToken = "valid_token"
        mockNetworkService.mockError = TestDataFactory.networkError
        
        // When: 删除第一个工作空间
        let indexSet = IndexSet(integer: 0)
        await viewModel.deleteWorkspace(at: indexSet)
        
        // Then: 验证错误处理
        XCTAssertEqual(viewModel.workspaces.count, 3) // 列表未变化
        XCTAssertEqual(viewModel.errorMessage, "删除失败：服务器错误")
        XCTAssertEqual(mockNetworkService.deleteWorkspaceCallCount, 1)
    }
    
    func testDeleteWorkspaceNoToken() async {
        // Given: 有工作空间数据，但没有 token
        let sampleWorkspaces = TestDataFactory.sampleWorkspaces
        mockNetworkService.mockWorkspaces = sampleWorkspaces
        mockKeychainHelper.mockToken = "valid_token"
        await viewModel.loadWorkspaces()
        
        // 设置 keychain 错误
        mockKeychainHelper.mockToken = nil
        
        // When: 删除工作空间
        let indexSet = IndexSet(integer: 0)
        await viewModel.deleteWorkspace(at: indexSet)
        
        // Then: 验证错误处理
        XCTAssertEqual(viewModel.errorMessage, "删除失败：未找到登录令牌")
        XCTAssertEqual(mockNetworkService.deleteWorkspaceCallCount, 0)
    }
    
    // MARK: - 刷新测试
    
    func testRefreshSuccess() async {
        // Given: 有初始数据
        let sampleWorkspaces = TestDataFactory.sampleWorkspaces
        mockNetworkService.mockWorkspaces = sampleWorkspaces
        mockKeychainHelper.mockToken = "valid_token"
        await viewModel.loadWorkspaces()
        
        // 修改 mock 数据
        let newWorkspaces = [TestDataFactory.sampleWorkspace]
        mockNetworkService.mockWorkspaces = newWorkspaces
        
        // When: 刷新
        await viewModel.refresh()
        
        // Then: 验证刷新结果
        XCTAssertEqual(viewModel.workspaces.count, 1)
        XCTAssertFalse(viewModel.isRefreshing)
        XCTAssertEqual(mockNetworkService.getWorkspacesCallCount, 2) // 初始加载 + 刷新
    }
    
    // MARK: - 注销测试
    
    func testLogoutSuccess() {
        // Given: keychain 清除成功
        mockKeychainHelper.mockError = nil
        
        // When: 注销
        viewModel.logout()
        
        // Then: 验证成功处理
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(mockKeychainHelper.clearAllCallCount, 1)
    }
    
    func testLogoutKeychainError() {
        // Given: keychain 清除失败
        mockKeychainHelper.mockError = KeychainError.unhandledError(status: -34018) // 示例错误状态
        
        // When: 注销
        viewModel.logout()
        
        // Then: 验证错误处理
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.errorMessage!.hasPrefix("注销失败："))
    }
    
    // MARK: - 边界条件测试
    
    func testLoadWorkspacesEmptyResponse() async {
        // Given: 空响应
        mockNetworkService.mockWorkspaces = []
        mockKeychainHelper.mockToken = "valid_token"
        
        // When: 加载工作空间
        await viewModel.loadWorkspaces()
        
        // Then: 验证空状态处理
        XCTAssertEqual(viewModel.workspaces.count, 0)
        XCTAssertFalse(viewModel.hasWorkspaces)
        XCTAssertEqual(viewModel.workspaceCount, 0)
    }
    
    func testCreateWorkspaceWithSpecialCharacters() async {
        // Given: 特殊字符名称
        let createResponse = TestDataFactory.sampleCreateResponse
        mockNetworkService.mockCreateResponse = createResponse
        mockKeychainHelper.mockToken = "valid_token"
        
        // When: 创建工作空间
        let result = await viewModel.createWorkspace(name: "工作空间@#$%")
        
        // Then: 验证结果
        XCTAssertTrue(result)
        XCTAssertEqual(viewModel.workspaces.count, 1)
    }
    
    func testDeleteWorkspaceInvalidIndex() async {
        // Given: 没有工作空间
        viewModel.workspaces = []
        mockKeychainHelper.mockToken = "valid_token"
        
        // When: 删除无效索引
        let indexSet = IndexSet(integer: 10)
        await viewModel.deleteWorkspace(at: indexSet)
        
        // Then: 验证没有崩溃，并且没有调用网络服务
        XCTAssertEqual(viewModel.errorMessage, "删除失败：索引越界")
        XCTAssertEqual(mockNetworkService.deleteWorkspaceCallCount, 0)
    }
}
