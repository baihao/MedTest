import XCTest
import Combine
@testable import MedTest

@MainActor
final class LabReportDetailViewModelTests: XCTestCase {
    
    // MARK: - Properties
    var viewModel: LabReportDetailViewModel!
    var mockNetworkService: MockNetworkService!
    var mockKeychainHelper: MockKeychainHelper!
    var mockImageStorageManager: MockImageStorageManager!
    var cancellables: Set<AnyCancellable>!
    
    // MARK: - Setup & Teardown
    override func setUp() {
        super.setUp()
        
        mockNetworkService = MockNetworkService()
        mockKeychainHelper = MockKeychainHelper()
        mockImageStorageManager = MockImageStorageManager()
        cancellables = Set<AnyCancellable>()
        
        viewModel = LabReportDetailViewModel(
            networkService: mockNetworkService,
            keychainHelper: mockKeychainHelper,
            imageStorageManager: mockImageStorageManager
        )
        
        // 重置 mock 状态
        mockNetworkService.reset()
        mockKeychainHelper.reset()
        mockImageStorageManager.reset()
    }
    
    override func tearDown() {
        viewModel = nil
        mockNetworkService = nil
        mockKeychainHelper = nil
        mockImageStorageManager = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Initial State Tests
    
    func testInitialState() {
        // Given & When: 初始状态
        // Then: 验证初始状态
        XCTAssertNil(viewModel.labReport)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.isSaving)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.hasUnsavedChanges)
        XCTAssertFalse(viewModel.hasImage)
        XCTAssertEqual(viewModel.modifiedItemsCount, 0)
    }
    
    func testInitWithDefaultDependencies() {
        // Given: 使用默认依赖初始化
        let defaultViewModel = LabReportDetailViewModel()
        
        // Then: 验证默认值
        XCTAssertNil(defaultViewModel.labReport)
        XCTAssertFalse(defaultViewModel.isLoading)
        XCTAssertFalse(defaultViewModel.isSaving)
        XCTAssertNil(defaultViewModel.errorMessage)
        XCTAssertFalse(defaultViewModel.hasUnsavedChanges)
        XCTAssertFalse(defaultViewModel.hasImage)
        XCTAssertEqual(defaultViewModel.modifiedItemsCount, 0)
    }
    
    // MARK: - Load Lab Report Detail Tests
    
    func testLoadLabReportDetailSuccess() async {
        // Given
        let labReportId = 1
        let mockToken = "mock_token"
        let mockLabReport = LabReport(
            id: labReportId,
            patient: "张三",
            reportTime: Date(),
            doctor: "李医生",
            reportImage: "report1.jpg",
            hospital: "北京医院",
            workspaceId: 1,
            ocrdataId: 101,
            createdAt: Date(),
            updatedAt: Date(),
            items: []
        )
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockLabReportDetail = mockLabReport
        mockImageStorageManager.mockImages[101] = UIImage() // 模拟图片存在
        
        // When
        await viewModel.loadLabReportDetail(labReportId: labReportId)
        
        // Then
        XCTAssertEqual(viewModel.labReport?.id, mockLabReport.id)
        XCTAssertEqual(viewModel.labReport?.patient, mockLabReport.patient)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.hasImage)
        XCTAssertEqual(mockNetworkService.getLabReportDetailCallCount, 1)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 1)
        XCTAssertEqual(mockImageStorageManager.getImageCallCount, 1)
    }
    
    func testLoadLabReportDetailFailure() async {
        // Given
        let labReportId = 1
        let mockToken = "mock_token"
        let mockError = NetworkError.serverError("服务器错误")
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockError = mockError
        
        // When
        await viewModel.loadLabReportDetail(labReportId: labReportId)
        
        // Then
        XCTAssertNil(viewModel.labReport)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.errorMessage, "加载失败: 服务器错误")
        XCTAssertFalse(viewModel.hasImage)
        XCTAssertEqual(mockNetworkService.getLabReportDetailCallCount, 1)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 1)
    }
    
    func testLoadLabReportDetailKeychainError() async {
        // Given
        let labReportId = 1
        let mockError = KeychainError.itemNotFound
        
        mockKeychainHelper.mockError = mockError
        
        // When
        await viewModel.loadLabReportDetail(labReportId: labReportId)
        
        // Then
        XCTAssertNil(viewModel.labReport)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.errorMessage, "加载失败: 项目未找到")
        XCTAssertFalse(viewModel.hasImage)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 1)
        XCTAssertEqual(mockNetworkService.getLabReportDetailCallCount, 0)
    }
    
    func testLoadLabReportDetailNoImage() async {
        // Given
        let labReportId = 1
        let mockToken = "mock_token"
        let mockLabReport = LabReport(
            id: labReportId,
            patient: "张三",
            reportTime: Date(),
            doctor: "李医生",
            reportImage: "report1.jpg",
            hospital: "北京医院",
            workspaceId: 1,
            ocrdataId: 101,
            createdAt: Date(),
            updatedAt: Date(),
            items: []
        )
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockLabReportDetail = mockLabReport
        // 不设置图片，模拟图片不存在
        
        // When
        await viewModel.loadLabReportDetail(labReportId: labReportId)
        
        // Then
        XCTAssertEqual(viewModel.labReport?.id, mockLabReport.id)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.hasImage) // 没有图片
        XCTAssertEqual(mockImageStorageManager.getImageCallCount, 1)
    }
    
    // MARK: - Update Lab Report Item Tests
    
    func testUpdateLabReportItemSuccess() {
        // Given
        let item = LabReportItem(
            id: 1,
            labReportId: 1,
            itemName: "白细胞计数",
            result: "5.2",
            unit: "10^9/L",
            referenceValue: "3.5-9.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        let newResult = "5.5"
        mockImageStorageManager.mockImages[101] = UIImage() // 模拟图片存在
        viewModel.labReport = LabReport(
            id: 1,
            patient: "张三",
            reportTime: Date(),
            doctor: "李医生",
            reportImage: "report1.jpg",
            hospital: "北京医院",
            workspaceId: 1,
            ocrdataId: 101,
            createdAt: Date(),
            updatedAt: Date(),
            items: [item]
        )
        // 手动设置 hasImage 为 true，因为 checkImageAvailability 可能没有被调用
        viewModel.hasImage = true
        
        // When
        viewModel.updateLabReportItem(item, newResult: newResult)
        
        // Then
        XCTAssertTrue(viewModel.hasUnsavedChanges)
        XCTAssertEqual(viewModel.modifiedItemsCount, 1)
        XCTAssertTrue(viewModel.isItemModified(item.id))
    }
    
    func testUpdateLabReportItemNoImage() {
        // Given
        let item = LabReportItem(
            id: 1,
            labReportId: 1,
            itemName: "白细胞计数",
            result: "5.2",
            unit: "10^9/L",
            referenceValue: "3.5-9.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        let newResult = "5.5"
        viewModel.hasImage = false
        
        // When
        viewModel.updateLabReportItem(item, newResult: newResult)
        
        // Then
        XCTAssertFalse(viewModel.hasUnsavedChanges)
        XCTAssertEqual(viewModel.modifiedItemsCount, 0)
        XCTAssertFalse(viewModel.isItemModified(item.id))
    }
    
    func testUpdateLabReportItemMultipleItems() {
        // Given
        let item1 = LabReportItem(
            id: 1,
            labReportId: 1,
            itemName: "白细胞计数",
            result: "5.2",
            unit: "10^9/L",
            referenceValue: "3.5-9.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        let item2 = LabReportItem(
            id: 2,
            labReportId: 1,
            itemName: "红细胞计数",
            result: "4.5",
            unit: "10^12/L",
            referenceValue: "4.0-5.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        mockImageStorageManager.mockImages[101] = UIImage()
        viewModel.labReport = LabReport(
            id: 1,
            patient: "张三",
            reportTime: Date(),
            doctor: "李医生",
            reportImage: "report1.jpg",
            hospital: "北京医院",
            workspaceId: 1,
            ocrdataId: 101,
            createdAt: Date(),
            updatedAt: Date(),
            items: [item1, item2]
        )
        // 手动设置 hasImage 为 true，因为 checkImageAvailability 可能没有被调用
        viewModel.hasImage = true
        
        // When
        viewModel.updateLabReportItem(item1, newResult: "5.5")
        viewModel.updateLabReportItem(item2, newResult: "4.8")
        
        // Then
        XCTAssertTrue(viewModel.hasUnsavedChanges)
        XCTAssertEqual(viewModel.modifiedItemsCount, 2)
        XCTAssertTrue(viewModel.isItemModified(item1.id))
        XCTAssertTrue(viewModel.isItemModified(item2.id))
    }
    
    // MARK: - Save Changes Tests
    
    func testSaveChangesSuccess() async {
        // Given
        let item = LabReportItem(
            id: 1,
            labReportId: 1,
            itemName: "白细胞计数",
            result: "5.5",
            unit: "10^9/L",
            referenceValue: "3.5-9.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        let mockToken = "mock_token"
        let mockUpdateResponse = LabReportItemUpdateResponse(
            success: true,
            message: "更新成功",
            data: LabReportItemUpdateResponseData(
                id: 1,
                labReportId: 1,
                itemName: "白细胞计数",
                result: "5.5",
                unit: "10^9/L",
                referenceValue: "3.5-9.5",
                updatedAt: "2024-01-01T00:00:00.000Z"
            )
        )
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockUpdateResponse = mockUpdateResponse
        viewModel.labReport = LabReport(
            id: 1,
            patient: "张三",
            reportTime: Date(),
            doctor: "李医生",
            reportImage: "report1.jpg",
            hospital: "北京医院",
            workspaceId: 1,
            ocrdataId: 101,
            createdAt: Date(),
            updatedAt: Date(),
            items: [item]
        )
        // 手动设置 hasImage 为 true，因为 checkImageAvailability 可能没有被调用
        viewModel.hasImage = true
        viewModel.updateLabReportItem(item, newResult: "5.5")
        
        // When
        let result = await viewModel.saveChanges()
        
        // Then
        XCTAssertTrue(result)
        XCTAssertFalse(viewModel.hasUnsavedChanges)
        XCTAssertFalse(viewModel.isSaving)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(viewModel.modifiedItemsCount, 0)
        XCTAssertEqual(mockNetworkService.updateLabReportItemCallCount, 1)
        XCTAssertEqual(mockImageStorageManager.moveImageCallCount, 1)
    }
    
    func testSaveChangesFailure() async {
        // Given
        let item = LabReportItem(
            id: 1,
            labReportId: 1,
            itemName: "白细胞计数",
            result: "5.5",
            unit: "10^9/L",
            referenceValue: "3.5-9.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        let mockToken = "mock_token"
        let mockError = NetworkError.serverError("保存失败")
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockError = mockError
        // 手动设置 hasImage 为 true，因为 checkImageAvailability 可能没有被调用
        viewModel.hasImage = true
        viewModel.updateLabReportItem(item, newResult: "5.5")
        
        // When
        let result = await viewModel.saveChanges()
        
        // Then
        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.hasUnsavedChanges)
        XCTAssertFalse(viewModel.isSaving)
        XCTAssertEqual(viewModel.errorMessage, "保存失败: 保存失败")
        XCTAssertEqual(viewModel.modifiedItemsCount, 1)
        XCTAssertEqual(mockNetworkService.updateLabReportItemCallCount, 1)
    }
    
    func testSaveChangesEmptyModifications() async {
        // Given: 没有修改的条目
        
        // When
        let result = await viewModel.saveChanges()
        
        // Then
        XCTAssertTrue(result)
        XCTAssertFalse(viewModel.hasUnsavedChanges)
        XCTAssertFalse(viewModel.isSaving)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(viewModel.modifiedItemsCount, 0)
        XCTAssertEqual(mockNetworkService.updateLabReportItemCallCount, 0)
    }
    
    func testSaveChangesKeychainError() async {
        // Given
        let item = LabReportItem(
            id: 1,
            labReportId: 1,
            itemName: "白细胞计数",
            result: "5.5",
            unit: "10^9/L",
            referenceValue: "3.5-9.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        let mockError = KeychainError.itemNotFound
        
        mockKeychainHelper.mockError = mockError
        // 手动设置 hasImage 为 true，因为 checkImageAvailability 可能没有被调用
        viewModel.hasImage = true
        viewModel.updateLabReportItem(item, newResult: "5.5")
        
        // When
        let result = await viewModel.saveChanges()
        
        // Then
        XCTAssertFalse(result)
        XCTAssertTrue(viewModel.hasUnsavedChanges)
        XCTAssertFalse(viewModel.isSaving)
        XCTAssertEqual(viewModel.errorMessage, "保存失败: 项目未找到")
        XCTAssertEqual(viewModel.modifiedItemsCount, 1)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 1)
        XCTAssertEqual(mockNetworkService.updateLabReportItemCallCount, 0)
    }
    
    // MARK: - Reset Changes Tests
    
    func testResetChanges() {
        // Given
        let item = LabReportItem(
            id: 1,
            labReportId: 1,
            itemName: "白细胞计数",
            result: "5.5",
            unit: "10^9/L",
            referenceValue: "3.5-9.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        // 手动设置 hasImage 为 true，因为 checkImageAvailability 可能没有被调用
        viewModel.hasImage = true
        viewModel.updateLabReportItem(item, newResult: "5.5")
        XCTAssertTrue(viewModel.hasUnsavedChanges)
        XCTAssertEqual(viewModel.modifiedItemsCount, 1)
        
        // When
        viewModel.resetChanges()
        
        // Then
        XCTAssertFalse(viewModel.hasUnsavedChanges)
        XCTAssertEqual(viewModel.modifiedItemsCount, 0)
        XCTAssertFalse(viewModel.isItemModified(item.id))
    }
    
    // MARK: - Item Modification Tracking Tests
    
    func testIsItemModified() {
        // Given
        let item = LabReportItem(
            id: 1,
            labReportId: 1,
            itemName: "白细胞计数",
            result: "5.2",
            unit: "10^9/L",
            referenceValue: "3.5-9.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        mockImageStorageManager.mockImages[101] = UIImage()
        viewModel.labReport = LabReport(
            id: 1,
            patient: "张三",
            reportTime: Date(),
            doctor: "李医生",
            reportImage: "report1.jpg",
            hospital: "北京医院",
            workspaceId: 1,
            ocrdataId: 101,
            createdAt: Date(),
            updatedAt: Date(),
            items: [item]
        )
        // 手动设置 hasImage 为 true，因为 checkImageAvailability 可能没有被调用
        viewModel.hasImage = true
        // 手动设置 hasImage 为 true，因为 checkImageAvailability 可能没有被调用
        viewModel.hasImage = true
        
        // When & Then
        XCTAssertFalse(viewModel.isItemModified(item.id))
        
        viewModel.updateLabReportItem(item, newResult: "5.5")
        XCTAssertTrue(viewModel.isItemModified(item.id))
        
        viewModel.resetChanges()
        XCTAssertFalse(viewModel.isItemModified(item.id))
    }
    
    func testModifiedItemsCount() {
        // Given
        let item1 = LabReportItem(
            id: 1,
            labReportId: 1,
            itemName: "白细胞计数",
            result: "5.2",
            unit: "10^9/L",
            referenceValue: "3.5-9.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        let item2 = LabReportItem(
            id: 2,
            labReportId: 1,
            itemName: "红细胞计数",
            result: "4.5",
            unit: "10^12/L",
            referenceValue: "4.0-5.5",
            createdAt: "2024-01-01T00:00:00.000Z",
            updatedAt: "2024-01-01T00:00:00.000Z"
        )
        mockImageStorageManager.mockImages[101] = UIImage()
        viewModel.labReport = LabReport(
            id: 1,
            patient: "张三",
            reportTime: Date(),
            doctor: "李医生",
            reportImage: "report1.jpg",
            hospital: "北京医院",
            workspaceId: 1,
            ocrdataId: 101,
            createdAt: Date(),
            updatedAt: Date(),
            items: [item1, item2]
        )
        // 手动设置 hasImage 为 true，因为 checkImageAvailability 可能没有被调用
        viewModel.hasImage = true
        
        // When & Then
        XCTAssertEqual(viewModel.modifiedItemsCount, 0)
        
        viewModel.updateLabReportItem(item1, newResult: "5.5")
        XCTAssertEqual(viewModel.modifiedItemsCount, 1)
        
        viewModel.updateLabReportItem(item2, newResult: "4.8")
        XCTAssertEqual(viewModel.modifiedItemsCount, 2)
        
        viewModel.resetChanges()
        XCTAssertEqual(viewModel.modifiedItemsCount, 0)
    }
}
