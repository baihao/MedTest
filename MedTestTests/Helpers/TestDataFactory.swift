import Foundation
@testable import MedTest

struct TestDataFactory {
    
    // MARK: - Workspace 测试数据
    static var sampleWorkspace: Workspace {
        Workspace(
            id: 1,
            name: "测试工作空间",
            userId: 1,
            createdAt: "2024-01-01T00:00:00Z",
            updatedAt: "2024-01-01T00:00:00Z",
            reportCount: 5
        )
    }
    
    static var sampleWorkspaces: [Workspace] {
        [
            Workspace(id: 1, name: "工作空间1", userId: 1, createdAt: "2024-01-01T00:00:00Z", updatedAt: "2024-01-01T00:00:00Z", reportCount: 3),
            Workspace(id: 2, name: "工作空间2", userId: 1, createdAt: "2024-01-01T00:00:00Z", updatedAt: "2024-01-01T00:00:00Z", reportCount: 7),
            Workspace(id: 3, name: "工作空间3", userId: 1, createdAt: "2024-01-01T00:00:00Z", updatedAt: "2024-01-01T00:00:00Z", reportCount: 0)
        ]
    }
    
    // MARK: - CreateWorkspaceResponse 测试数据
    static var sampleCreateResponse: CreateWorkspaceResponse {
        CreateWorkspaceResponse(
            id: 999,
            name: "新工作空间",
            userId: 1,
            createdAt: "2024-01-01T00:00:00Z",
            updatedAt: "2024-01-01T00:00:00Z"
        )
    }
    
    // MARK: - DeleteWorkspaceResponse 测试数据
    static var sampleDeleteResponse: DeleteWorkspaceResponse {
        DeleteWorkspaceResponse(
            id: 123
        )
    }
    
    // MARK: - LoginViewModel 测试数据
    static var sampleLoginResponse: LoginResponse {
        LoginResponse(
            username: "testuser",
            token: "test_token_123"
        )
    }
    
    static var sampleTokenValidationResponse: TokenValidationResponse {
        TokenValidationResponse(
            valid: true,
            username: "testuser",
            expiresAt: Int(Date().timeIntervalSince1970) + 3600
        )
    }
    
    static var sampleExpiredTokenValidationResponse: TokenValidationResponse {
        TokenValidationResponse(
            valid: false,
            username: "testuser",
            expiresAt: Int(Date().timeIntervalSince1970) - 3600
        )
    }
    
    // MARK: - 错误测试数据
    static var networkError: Error {
        NetworkError.serverError("服务器错误")
    }
    
    // MARK: - 时间相关测试数据
    static var pastDate: Date {
        Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
    }
    
    static var futureDate: Date {
        Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    }
}
