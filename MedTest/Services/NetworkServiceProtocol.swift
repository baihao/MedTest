import Foundation

// MARK: - Network Service Protocol
// 定义网络服务接口，用于依赖注入和测试
protocol NetworkServiceProtocol {
    // MARK: - Health Check
    func checkHealth() async throws -> String
    
    // MARK: - Authentication
    func login(username: String, password: String) async throws -> LoginResponse
    func checkToken(username: String, token: String) async throws -> TokenValidationResponse
    
    // MARK: - Workspace Management
    func getWorkspaces(token: String) async throws -> [Workspace]
    func createWorkspace(name: String, token: String) async throws -> CreateWorkspaceResponse
    func deleteWorkspace(workspaceId: Int, token: String) async throws -> DeleteWorkspaceResponse
    
    // MARK: - Lab Report Management
    func getLabReportCount(workspaceId: Int, token: String) async throws -> Int
    func getLabReports(workspaceId: Int, token: String) async throws -> [LabReport]
    func getLabReportDetail(labReportId: Int, token: String) async throws -> LabReport
    func updateLabReportItem(labReportItemId: Int, request: LabReportItemUpdateRequest, token: String) async throws -> LabReportItemUpdateResponse
    
    // MARK: - OCR Data Management
    func uploadOCRData(workspaceId: Int, ocrDataArray: [OCRDataItem], token: String) async throws -> OCRDataUploadResponse
    func checkOCRDataProcessingStatus(workspaceId: Int, ocrDataIds: [Int], token: String) async throws -> [LabReport]
}

// MARK: - Network Service Implementation
// 让 NetworkService 实现 NetworkServiceProtocol
extension NetworkService: NetworkServiceProtocol {}
