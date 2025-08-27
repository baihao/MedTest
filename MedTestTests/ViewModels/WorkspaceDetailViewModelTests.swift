import XCTest
import Combine
@testable import MedTest

@MainActor
final class WorkspaceDetailViewModelTests: XCTestCase {
    
    // MARK: - Properties
    var viewModel: WorkspaceDetailViewModel!
    var mockNetworkService: MockNetworkService!
    var mockKeychainHelper: MockKeychainHelper!
    var mockTextRecognizerHelper: MockTextRecognizerHelper!
    var cancellables: Set<AnyCancellable>!
    
    // MARK: - Setup & Teardown
    override func setUp() {
        super.setUp()
        
        mockNetworkService = MockNetworkService()
        mockKeychainHelper = MockKeychainHelper()
        mockTextRecognizerHelper = MockTextRecognizerHelper()
        cancellables = Set<AnyCancellable>()
        
        // 使用依赖注入初始化 ViewModel
        viewModel = WorkspaceDetailViewModel(
            networkService: mockNetworkService,
            keychainHelper: mockKeychainHelper,
            textRecognizerHelper: mockTextRecognizerHelper
        )
        
        // 重置 mock 状态
        mockNetworkService.reset()
        mockKeychainHelper.reset()
        mockTextRecognizerHelper.reset()
    }
    
    override func tearDown() {
        viewModel = nil
        mockNetworkService = nil
        mockKeychainHelper = nil
        mockTextRecognizerHelper = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInitialState() {
        // Given & When: 初始状态
        // Then: 验证初始状态
        XCTAssertEqual(viewModel.labReports.count, 0)
        XCTAssertEqual(viewModel.processingReports.count, 0)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isRefreshing)
    }
    
    func testInitWithDefaultDependencies() {
        // Given: 使用默认依赖初始化
        let defaultViewModel = WorkspaceDetailViewModel()
        
        // Then: 验证默认值
        XCTAssertEqual(defaultViewModel.labReports.count, 0)
        XCTAssertEqual(defaultViewModel.processingReports.count, 0)
        XCTAssertFalse(defaultViewModel.isLoading)
        XCTAssertNil(defaultViewModel.errorMessage)
        XCTAssertFalse(defaultViewModel.isRefreshing)
    }
    
    // MARK: - Load Lab Reports Tests
    
    func testLoadLabReportsSuccess() async {
        // Given
        let workspaceId = 1
        let mockToken = "mock_token"
        let mockReports = [
            LabReport(
                id: 1,
                patient: "张三",
                reportTime: Date(),
                doctor: "李医生",
                reportImage: "report1.jpg",
                hospital: "北京医院",
                workspaceId: workspaceId,
                ocrdataId: 101,
                createdAt: Date(),
                updatedAt: Date(),
                items: []
            )
        ]
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockLabReports = mockReports
        
        // When
        await viewModel.loadLabReports(workspaceId: workspaceId)
        
        // Then
        XCTAssertEqual(viewModel.labReports.count, 1)
        XCTAssertEqual(viewModel.labReports.first?.id, 1)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(mockNetworkService.getLabReportsCallCount, 1)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 1)
    }
    
    func testLoadLabReportsFailure() async {
        // Given
        let workspaceId = 1
        let mockToken = "mock_token"
        let mockError = NetworkError.serverError("服务器错误")
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockError = mockError
        
        // When
        await viewModel.loadLabReports(workspaceId: workspaceId)
        
        // Then
        XCTAssertEqual(viewModel.labReports.count, 0)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.errorMessage, mockError.localizedDescription)
        XCTAssertEqual(mockNetworkService.getLabReportsCallCount, 1)
    }
    
    func testLoadLabReportsKeychainError() async {
        // Given
        let workspaceId = 1
        let mockError = KeychainError.unhandledError(status: errSecItemNotFound)
        
        mockKeychainHelper.mockError = mockError
        
        // When
        await viewModel.loadLabReports(workspaceId: workspaceId)
        
        // Then
        XCTAssertEqual(viewModel.labReports.count, 0)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.errorMessage, mockError.localizedDescription)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 1)
        XCTAssertEqual(mockNetworkService.getLabReportsCallCount, 0)
    }
    
    func testLoadLabReportsPreventsDuplicateLoading() async {
        // Given
        let workspaceId = 1
        let mockToken = "mock_token"
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        viewModel.isLoading = true
        
        // When
        await viewModel.loadLabReports(workspaceId: workspaceId)
        
        // Then
        XCTAssertEqual(mockNetworkService.getLabReportsCallCount, 0)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 0)
    }
    
    // MARK: - Refresh Tests
    
    func testRefreshSuccess() async {
        // Given
        let workspaceId = 1
        let mockToken = "mock_token"
        let mockReports = [
            LabReport(
                id: 1,
                patient: "张三",
                reportTime: Date(),
                doctor: "李医生",
                reportImage: "report1.jpg",
                hospital: "北京医院",
                workspaceId: workspaceId,
                ocrdataId: 101,
                createdAt: Date(),
                updatedAt: Date(),
                items: []
            )
        ]
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockLabReports = mockReports
        
        // When
        await viewModel.refresh(workspaceId: workspaceId)
        
        // Then
        XCTAssertFalse(viewModel.isRefreshing)
        XCTAssertEqual(viewModel.labReports.count, 1)
        XCTAssertEqual(mockNetworkService.getLabReportsCallCount, 1)
    }
    
    // MARK: - Clear Data Tests
    
    func testClearData() {
        // Given
        viewModel.labReports = [
            LabReport(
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
                items: []
            )
        ]
        viewModel.processingReports = [
            ProcessingLabReport(
                ocrDataId: 101,
                reportImage: "report1.jpg",
                createdAt: Date()
            )
        ]
        viewModel.errorMessage = "测试错误"
        
        // When
        viewModel.clearData()
        
        // Then
        XCTAssertEqual(viewModel.labReports.count, 0)
        XCTAssertEqual(viewModel.processingReports.count, 0)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    // MARK: - Add Processing Report Tests
    
    func testAddProcessingReport() {
        // Given
        let ocrDataId = 101
        let reportImage = "report1.jpg"
        let initialCount = viewModel.processingReports.count
        
        // When
        viewModel.addProcessingReport(ocrDataId: ocrDataId, reportImage: reportImage)
        
        // Then
        XCTAssertEqual(viewModel.processingReports.count, initialCount + 1)
        XCTAssertEqual(viewModel.processingReports.first?.ocrDataId, ocrDataId)
        XCTAssertEqual(viewModel.processingReports.first?.reportImage, reportImage)
    }
    
    // MARK: - Upload OCR Data Tests
    
    func testUploadOCRDataSuccess() async throws {
        // Given
        let workspaceId = 1
        let mockToken = "mock_token"
        let imageData = "test_image_data".data(using: .utf8)!
        let mockUploadResponse = OCRDataUploadResponse(
            success: true,
            message: "上传成功",
            data: OCRDataUploadResponseData(
                createdCount: 1,
                workspaceId: workspaceId,
                workspaceName: "测试工作空间",
                ocrData: [
                    OCRDataInfo(
                        id: 201,
                        reportImage: "report_123.jpg",
                        workspaceId: workspaceId,
                        createdAt: "2024-01-01T00:00:00.000Z",
                        updatedAt: "2024-01-01T00:00:00.000Z"
                    )
                ]
            )
        )
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockOCRDataUploadResponse = mockUploadResponse
        
        // 设置 mock OCR 响应
        let mockOCRResponse = OCRPrimitiveResponse(
            totalTextsFound: 2,
            textResults: [
                OCRTextResult(x: 100, y: 200, text: "白细胞计数"),
                OCRTextResult(x: 300, y: 200, text: "5.2")
            ]
        )
        mockTextRecognizerHelper.mockOCRPrimitiveResponse = mockOCRResponse
        
        // When
        let result = try await viewModel.uploadOCRData(workspaceId: workspaceId, imageData: imageData)
        
        // Then
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.data.createdCount, 1)
        XCTAssertEqual(result.data.workspaceId, workspaceId)
        XCTAssertEqual(mockNetworkService.uploadOCRDataCallCount, 1)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 1)
    }
    
    func testUploadOCRDataNetworkFailure() async {
        // Given
        let workspaceId = 1
        let mockToken = "mock_token"
        let imageData = "test_image_data".data(using: .utf8)!
        let mockError = NetworkError.serverError("网络错误")
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockError = mockError
        
        // 设置 mock OCR 响应
        let mockOCRResponse = OCRPrimitiveResponse(
            totalTextsFound: 2,
            textResults: [
                OCRTextResult(x: 100, y: 200, text: "白细胞计数"),
                OCRTextResult(x: 300, y: 200, text: "5.2")
            ]
        )
        mockTextRecognizerHelper.mockOCRPrimitiveResponse = mockOCRResponse
        
        // When & Then
        do {
            _ = try await viewModel.uploadOCRData(workspaceId: workspaceId, imageData: imageData)
            XCTFail("应该抛出错误")
        } catch {
            XCTAssertEqual(error as? NetworkError, mockError)
        }
        
        XCTAssertEqual(mockNetworkService.uploadOCRDataCallCount, 1)
    }
    
    // MARK: - Check OCR Data Processing Status Tests
    
    func testCheckOCRDataProcessingStatusSuccess() async {
        // Given
        let workspaceId = 1
        let mockToken = "mock_token"
        let mockCompletedReports = [
            LabReport(
                id: 1,
                patient: "张三",
                reportTime: Date(),
                doctor: "李医生",
                reportImage: "report1.jpg",
                hospital: "北京医院",
                workspaceId: workspaceId,
                ocrdataId: 101,
                createdAt: Date(),
                updatedAt: Date(),
                items: []
            )
        ]
        
        // 添加处理中的报告
        viewModel.addProcessingReport(ocrDataId: 101, reportImage: "report1.jpg")
        viewModel.addProcessingReport(ocrDataId: 102, reportImage: "report2.jpg")
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockLabReports = mockCompletedReports
        
        // When
        await viewModel.checkOCRDataProcessingStatus(workspaceId: workspaceId)
        
        // Then
        XCTAssertEqual(viewModel.processingReports.count, 1) // 102 还在处理中
        XCTAssertEqual(viewModel.labReports.count, 1) // 101 已完成
        XCTAssertEqual(mockNetworkService.checkOCRDataProcessingStatusCallCount, 1)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 1)
    }
    
    func testCheckOCRDataProcessingStatusEmptyProcessingReports() async {
        // Given
        let workspaceId = 1
        
        // When
        await viewModel.checkOCRDataProcessingStatus(workspaceId: workspaceId)
        
        // Then
        XCTAssertEqual(mockNetworkService.checkOCRDataProcessingStatusCallCount, 0)
        XCTAssertEqual(mockKeychainHelper.retrieveStringCallCount, 0)
    }
    
    func testCheckOCRDataProcessingStatusNetworkFailure() async {
        // Given
        let workspaceId = 1
        let mockToken = "mock_token"
        let mockError = NetworkError.serverError("网络错误")
        
        // 添加处理中的报告
        viewModel.addProcessingReport(ocrDataId: 101, reportImage: "report1.jpg")
        
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = mockToken
        mockNetworkService.mockError = mockError
        
        // When
        await viewModel.checkOCRDataProcessingStatus(workspaceId: workspaceId)
        
        // Then
        XCTAssertEqual(viewModel.processingReports.count, 1) // 没有变化
        XCTAssertEqual(viewModel.labReports.count, 0) // 没有变化
        XCTAssertEqual(mockNetworkService.checkOCRDataProcessingStatusCallCount, 1)
    }
    
    // MARK: - Process Completed Reports Tests
    
    func testProcessCompletedReports() async {
        // Given
        let workspaceId = 1
        let completedReports = [
            LabReport(
                id: 1,
                patient: "张三",
                reportTime: Date(),
                doctor: "李医生",
                reportImage: "report1.jpg",
                hospital: "北京医院",
                workspaceId: workspaceId,
                ocrdataId: 101,
                createdAt: Date(),
                updatedAt: Date(),
                items: []
            ),
            LabReport(
                id: 2,
                patient: "李四",
                reportTime: Date(),
                doctor: "王医生",
                reportImage: "report2.jpg",
                hospital: "上海医院",
                workspaceId: workspaceId,
                ocrdataId: 102,
                createdAt: Date(),
                updatedAt: Date(),
                items: []
            )
        ]
        
        // 添加处理中的报告
        viewModel.addProcessingReport(ocrDataId: 101, reportImage: "report1.jpg")
        viewModel.addProcessingReport(ocrDataId: 102, reportImage: "report2.jpg")
        viewModel.addProcessingReport(ocrDataId: 103, reportImage: "report3.jpg")
        
        let initialProcessingCount = viewModel.processingReports.count
        let initialLabReportsCount = viewModel.labReports.count
        
        // 设置 mock 数据
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = "mock_token"
        mockNetworkService.mockLabReports = completedReports
        
        // When
        await viewModel.checkOCRDataProcessingStatus(workspaceId: workspaceId)
        
        // Then
        XCTAssertEqual(viewModel.processingReports.count, 1) // 103 还在处理中
        XCTAssertEqual(viewModel.labReports.count, 2) // 1 和 2 已完成
        XCTAssertEqual(viewModel.processingReports.first?.ocrDataId, 103)
    }
    
    func testProcessCompletedReportsWithDuplicateLabReports() async {
        // Given
        let workspaceId = 1
        let existingReport = LabReport(
            id: 1,
            patient: "张三",
            reportTime: Date(),
            doctor: "李医生",
            reportImage: "report1.jpg",
            hospital: "北京医院",
            workspaceId: workspaceId,
            ocrdataId: 101,
            createdAt: Date(),
            updatedAt: Date(),
            items: []
        )
        
        let completedReports = [existingReport]
        
        // 添加已存在的报告
        viewModel.labReports = [existingReport]
        
        // 添加处理中的报告
        viewModel.addProcessingReport(ocrDataId: 101, reportImage: "report1.jpg")
        
        let initialLabReportsCount = viewModel.labReports.count
        
        // 设置 mock 数据
        mockKeychainHelper.mockSavedStrings[Constants.Keychain.tokenKey] = "mock_token"
        mockNetworkService.mockLabReports = completedReports
        
        // When
        await viewModel.checkOCRDataProcessingStatus(workspaceId: workspaceId)
        
        // Then
        XCTAssertEqual(viewModel.labReports.count, initialLabReportsCount) // 不应该重复添加
        XCTAssertEqual(viewModel.processingReports.count, 0) // 应该被移除
    }
}
