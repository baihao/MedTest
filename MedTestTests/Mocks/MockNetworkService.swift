import Foundation
@testable import MedTest

class MockNetworkService: NetworkServiceProtocol {
    var mockWorkspaces: [Workspace] = []
    var mockError: Error?
    var mockCreateResponse: CreateWorkspaceResponse?
    var mockDeleteResponse: DeleteWorkspaceResponse?
    var mockReportCount: Int = 0
    var mockReportCounts: [Int: Int] = [:] // 为每个 workspaceId 提供不同的报告数量
    var mockReportCountErrors: [Int: Error] = [:] // 为每个 workspaceId 提供错误
    
    // 新增：LoginViewModel 相关的 mock 属性
    var mockHealthResponse: String = "健康检查通过"
    var mockHealthError: Error?
    var mockLoginResponse: LoginResponse?
    var mockLoginError: Error?
    var mockTokenValidationResponse: TokenValidationResponse?
    var mockTokenValidationError: Error?
    
    // 记录方法调用次数
    var getWorkspacesCallCount = 0
    var createWorkspaceCallCount = 0
    var deleteWorkspaceCallCount = 0
    var getLabReportCountCallCount = 0
    
    // 新增：LoginViewModel 相关的方法调用计数
    var checkHealthCallCount = 0
    var loginCallCount = 0
    var checkTokenCallCount = 0
    
    // 新增：WorkspaceDetailViewModel 相关的 mock 属性
    var mockLabReports: [LabReport] = []
    var mockOCRDataUploadResponse: OCRDataUploadResponse?
    var getLabReportsCallCount = 0
    var uploadOCRDataCallCount = 0
    var checkOCRDataProcessingStatusCallCount = 0
    
    // 新增：LabReportDetailViewModel 相关的 mock 属性
    var mockLabReportDetail: LabReport?
    var mockUpdateResponse: LabReportItemUpdateResponse?
    var getLabReportDetailCallCount = 0
    var updateLabReportItemCallCount = 0
    
    func getWorkspaces(token: String) async throws -> [Workspace] {
        getWorkspacesCallCount += 1
        
        if let error = mockError {
            throw error
        }
        return mockWorkspaces
    }
    
    func createWorkspace(name: String, token: String) async throws -> CreateWorkspaceResponse {
        createWorkspaceCallCount += 1
        
        if let error = mockError {
            throw error
        }
        
        return mockCreateResponse ?? CreateWorkspaceResponse(
            id: 999,
            name: name,
            userId: 1,
            createdAt: "2024-01-01T00:00:00Z",
            updatedAt: "2024-01-01T00:00:00Z"
        )
    }
    
    func deleteWorkspace(workspaceId: Int, token: String) async throws -> DeleteWorkspaceResponse {
        deleteWorkspaceCallCount += 1
        
        if let error = mockError {
            throw error
        }
        
        return mockDeleteResponse ?? DeleteWorkspaceResponse(
            id: workspaceId
        )
    }
    
    func getLabReportCount(workspaceId: Int, token: String) async throws -> Int {
        getLabReportCountCallCount += 1
        
        if let error = mockReportCountErrors[workspaceId] ?? mockError {
            throw error
        }
        
        // 优先使用特定 workspaceId 的报告数量，否则使用通用数量
        return mockReportCounts[workspaceId] ?? mockReportCount
    }
    
    // 重置 Mock 状态
    func reset() {
        mockWorkspaces = []
        mockError = nil
        mockCreateResponse = nil
        mockDeleteResponse = nil
        mockReportCount = 0
        mockReportCounts.removeAll()
        mockReportCountErrors.removeAll()
        
        // 新增：LoginViewModel 相关的 mock 属性重置
        mockHealthResponse = "健康检查通过"
        mockHealthError = nil
        mockLoginResponse = nil
        mockLoginError = nil
        mockTokenValidationResponse = nil
        mockTokenValidationError = nil
        
        getWorkspacesCallCount = 0
        createWorkspaceCallCount = 0
        deleteWorkspaceCallCount = 0
        getLabReportCountCallCount = 0
        
        // 新增：LoginViewModel 相关的方法调用计数重置
        checkHealthCallCount = 0
        loginCallCount = 0
        checkTokenCallCount = 0
        
        // 新增：WorkspaceDetailViewModel 相关的 mock 属性重置
        mockLabReports.removeAll()
        mockOCRDataUploadResponse = nil
        getLabReportsCallCount = 0
        uploadOCRDataCallCount = 0
        checkOCRDataProcessingStatusCallCount = 0
        
        // 新增：LabReportDetailViewModel 相关的 mock 属性重置
        mockLabReportDetail = nil
        mockUpdateResponse = nil
        getLabReportDetailCallCount = 0
        updateLabReportItemCallCount = 0
    }
    
    // MARK: - Lab Report Management
    func getLabReports(workspaceId: Int, token: String) async throws -> [LabReport] {
        getLabReportsCallCount += 1
        
        if let error = mockError {
            throw error
        }
        
        return mockLabReports
    }
    
    func getLabReportDetail(labReportId: Int, token: String) async throws -> LabReport {
        getLabReportDetailCallCount += 1
        if let error = mockError {
            throw error
        }
        return mockLabReportDetail ?? LabReport(
            id: labReportId,
            patient: "测试患者",
            reportTime: Date(),
            doctor: "测试医生",
            reportImage: "test.jpg",
            hospital: "测试医院",
            workspaceId: 1,
            ocrdataId: 101,
            createdAt: Date(),
            updatedAt: Date(),
            items: []
        )
    }
    
    func updateLabReportItem(labReportItemId: Int, request: LabReportItemUpdateRequest, token: String) async throws -> LabReportItemUpdateResponse {
        updateLabReportItemCallCount += 1
        if let error = mockError {
            throw error
        }
        return mockUpdateResponse ?? LabReportItemUpdateResponse(
            success: true,
            message: "更新成功",
            data: LabReportItemUpdateResponseData(
                id: labReportItemId,
                labReportId: 1,
                itemName: request.itemName,
                result: request.result,
                unit: request.unit,
                referenceValue: request.referenceValue,
                updatedAt: "2024-01-01T00:00:00.000Z"
            )
        )
    }
    
    // MARK: - OCR Data Management
    func uploadOCRData(workspaceId: Int, ocrDataArray: [OCRDataItem], token: String) async throws -> OCRDataUploadResponse {
        uploadOCRDataCallCount += 1
        
        if let error = mockError {
            throw error
        }
        
        return mockOCRDataUploadResponse ?? OCRDataUploadResponse(
            success: true,
            message: "Mock upload success",
            data: OCRDataUploadResponseData(
                createdCount: 1,
                workspaceId: workspaceId,
                workspaceName: "Mock Workspace",
                ocrData: []
            )
        )
    }
    
    func checkOCRDataProcessingStatus(workspaceId: Int, ocrDataIds: [Int], token: String) async throws -> [LabReport] {
        checkOCRDataProcessingStatusCallCount += 1
        
        if let error = mockError {
            throw error
        }
        
        return mockLabReports
    }
    
    // MARK: - Health Check
    func checkHealth() async throws -> String {
        checkHealthCallCount += 1
        
        if let error = mockHealthError {
            throw error
        }
        return mockHealthResponse
    }
    
    // MARK: - Authentication
    func login(username: String, password: String) async throws -> LoginResponse {
        loginCallCount += 1
        
        if let error = mockLoginError {
            throw error
        }
        
        guard let response = mockLoginResponse else {
            throw NetworkError.serverError("Mock login response not set")
        }
        return response
    }
    
    func checkToken(username: String, token: String) async throws -> TokenValidationResponse {
        checkTokenCallCount += 1
        
        if let error = mockTokenValidationError {
            throw error
        }
        
        guard let response = mockTokenValidationResponse else {
            throw NetworkError.serverError("Mock token validation response not set")
        }
        return response
    }
}
