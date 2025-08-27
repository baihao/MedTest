//
//  TestConfiguration.swift
//  MedTestUITests
//
//  Created by hao bai on 2025/7/4.
//

import Foundation

struct TestConfiguration {
    
    // MARK: - Mock Server Configuration
    static let mockServerURL = "http://localhost:3000"
    static let mockServerHealthEndpoint = "/health/test"
    static let mockServerLoginEndpoint = "/login"
    
    // MARK: - Test Credentials
    struct TestCredentials {
        static let validUsername = "alice"
        static let validPassword = "mypassword"
        static let invalidUsername = "wronguser"
        static let invalidPassword = "wrongpass"
        static let anotherValidUsername = "bob"
        static let anotherValidPassword = "mypassword"
    }
    
    // MARK: - Test Data
    struct TestData {
        static let validLoginResponse = """
        {
            "username": "alice",
            "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MSwidXNlcm5hbWUiOiJhbGljZSIsImlhdCI6MTY5ODg4ODg4OCwiZXhwIjoxNjk4ODkyNDg4fQ.abc123..."
        }
        """
        
        static let invalidCredentialsError = """
        {
            "error": "Invalid credentials"
        }
        """
        
        static let missingCredentialsError = """
        {
            "error": "Username and password are required"
        }
        """
    }
    
    // MARK: - Test Timeouts
    struct Timeouts {
        static let elementExistence = 5.0
        static let serverHealthCheck = 10.0
        static let loginRequest = 10.0
        static let alertDisplay = 3.0
        static let loadingIndicator = 10.0
    }
    
    // MARK: - Test Expectations
    struct Expectations {
        static let serverHealthyMessage = "服务器连接正常"
        static let serverUnhealthyMessage = "服务器连接失败"
        static let serverCheckingMessage = "检查服务器状态..."
        static let loginSuccessTitle = "登录成功"
        static let loginFailureTitle = "登录失败"
        static let registerFeatureTitle = "注册功能"
    }
    
    // MARK: - UI Element Identifiers
    struct UIElements {
        static let logoImage = "cross.case.fill"
        static let titleLabel = "欢迎使用"
        static let subtitleLabel = "安全便捷的检验报告管理"
        static let usernameField = "手机号"
        static let passwordField = "密码"
        static let loginButton = "登录"
        static let registerButton = "还没有账号？立即注册"
    }
    
    // MARK: - Helper Methods
    
    /// 检查Mock Server是否正在运行
    static func isMockServerRunning() -> Bool {
        guard let url = URL(string: "\(mockServerURL)\(mockServerHealthEndpoint)") else {
            return false
        }
        
        let semaphore = DispatchSemaphore(value: 0)
        var isRunning = false
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let httpResponse = response as? HTTPURLResponse {
                isRunning = httpResponse.statusCode == 200
            }
            semaphore.signal()
        }
        
        task.resume()
        semaphore.wait()
        
        return isRunning
    }
    
    /// 启动Mock Server的说明
    static func getMockServerStartupInstructions() -> String {
        return """
        要运行这些测试，请确保Mock Server正在运行：
        
        1. 打开终端
        2. 导航到mockServer目录：cd mockServer
        3. 安装依赖：npm install
        4. 启动服务器：npm start
        5. 确保服务器在 http://localhost:3000 运行
        
        或者使用开发模式（自动重启）：
        npm run dev
        """
    }
    
    /// 获取测试环境信息
    static func getTestEnvironmentInfo() -> String {
        let serverStatus = isMockServerRunning() ? "运行中" : "未运行"
        let serverURL = mockServerURL
        
        return """
        测试环境信息：
        - Mock Server: \(serverStatus)
        - 服务器地址: \(serverURL)
        - 测试账号: \(TestCredentials.validUsername)/\(TestCredentials.validPassword)
        - 备用账号: \(TestCredentials.anotherValidUsername)/\(TestCredentials.anotherValidPassword)
        """
    }
}
