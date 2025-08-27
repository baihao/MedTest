import Foundation
import os.log

enum NetworkError: Error, LocalizedError, Equatable {
    case invalidURL
    case networkError(Error)
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case serverError(String)
    case authenticationFailed(String)
    case notFound
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的URL"
        case .networkError(let error):
            return "网络错误: \(error.localizedDescription)"
        case .invalidResponse:
            return "无效的响应"
        case .httpError(let code):
            return "HTTP错误: \(code)"
        case .decodingError(let error):
            return "数据解析错误: \(error.localizedDescription)"
        case .serverError(let message):
            return message
        case .authenticationFailed(let message):
            return "认证失败: \(message)"
        case .notFound:
            return "资源未找到"
        }
    }
    
    // MARK: - Equatable Implementation
    
    static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL),
             (.invalidResponse, .invalidResponse),
             (.notFound, .notFound):
            return true
            
        case (.httpError(let lhsCode), .httpError(let rhsCode)):
            return lhsCode == rhsCode
            
        case (.serverError(let lhsMessage), .serverError(let rhsMessage)):
            return lhsMessage == rhsMessage
            
        case (.authenticationFailed(let lhsMessage), .authenticationFailed(let rhsMessage)):
            return lhsMessage == rhsMessage
            
        case (.networkError(let lhsError), .networkError(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
            
        case (.decodingError(let lhsError), .decodingError(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
            
        default:
            return false
        }
    }
}

class NetworkService {
    static let shared = NetworkService()
    private let baseURL = Constants.API.baseURL
    private let logger = Logger(subsystem: "com.medtest.network", category: "NetworkService")
    
    private init() {}
    
    // MARK: - Logging Helpers
    private func logRequest(_ request: URLRequest, endpoint: String) {
        logger.info("🌐 REQUEST: \(endpoint)")
        logger.info("   URL: \(request.url?.absoluteString ?? "nil")")
        logger.info("   Method: \(request.httpMethod ?? "nil")")
        logger.info("   Headers: \(request.allHTTPHeaderFields ?? [:])")
        
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            logger.info("   Body: \(bodyString)")
        } else {
            logger.info("   Body: <empty>")
        }
    }
    
    private func logResponse(_ response: HTTPURLResponse, data: Data, endpoint: String, duration: TimeInterval) {
        logger.info("📥 RESPONSE: \(endpoint)")
        logger.info("   Status: \(response.statusCode)")
        logger.info("   Headers: \(response.allHeaderFields)")
        logger.info("   Duration: \(String(format: "%.2f", duration))ms")
        
        if let responseString = String(data: data, encoding: .utf8) {
            logger.info("   Body: \(responseString)")
        } else {
            logger.info("   Body: <non-utf8 data>")
        }
    }
    
    private func logError(_ error: Error, endpoint: String) {
        logger.error("❌ ERROR: \(endpoint) - \(error.localizedDescription)")
    }
    
    // MARK: - Health Check API
    func checkHealth() async throws -> String {
        let endpoint = "Health Check"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.healthEndpoint)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                return String(data: data, encoding: .utf8) ?? "健康检查通过"
            } else {
                let error = NetworkError.httpError(httpResponse.statusCode)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    // MARK: - Login API
    func login(username: String, password: String) async throws -> LoginResponse {
        let endpoint = "Login"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.loginEndpoint)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let loginData = ["username": username, "password": password]
        request.httpBody = try JSONEncoder().encode(loginData)
        
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                do {
                    let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: data)
                    return loginResponse
                } catch {
                    logError(NetworkError.invalidResponse, endpoint: endpoint)
                    throw NetworkError.invalidResponse
                }
            } else {
                // 尝试解析错误信息
                if let errorData = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                    let error = NetworkError.serverError(errorData.error)
                    logError(error, endpoint: endpoint)
                    throw error
                } else {
                    let error = NetworkError.serverError("登录失败: \(httpResponse.statusCode)")
                    logError(error, endpoint: endpoint)
                    throw error
                }
            }
        } catch {
            logError(error, endpoint: endpoint)
            if let networkError = error as? NetworkError {
                throw networkError
            }
            throw NetworkError.networkError(error)
        }
    }
    
    // MARK: - Workspace APIs
    func getWorkspaces(token: String) async throws -> [Workspace] {
        let endpoint = "Get Workspaces"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.workspaceEndpoint)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                let workspaces = try JSONDecoder().decode([Workspace].self, from: data)
                return workspaces
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    func createWorkspace(name: String, token: String) async throws -> CreateWorkspaceResponse {
        let endpoint = "Create Workspace"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.workspaceEndpoint)/create") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let createRequest = CreateWorkspaceRequest(name: name)
        request.httpBody = try JSONEncoder().encode(createRequest)
        
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 || httpResponse.statusCode == 201 {
                let createResponse = try JSONDecoder().decode(CreateWorkspaceResponse.self, from: data)
                return createResponse
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    func deleteWorkspace(workspaceId: Int, token: String) async throws -> DeleteWorkspaceResponse {
        let endpoint = "Delete Workspace"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.workspaceEndpoint)/delete/\(workspaceId)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                let deleteResponse = try JSONDecoder().decode(DeleteWorkspaceResponse.self, from: data)
                return deleteResponse
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    // MARK: - Lab Report Count API
    func getLabReportCount(workspaceId: Int, token: String) async throws -> Int {
        let endpoint = "Get Lab Report Count"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.labReportCountEndpoint)/\(workspaceId)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                let countResponse = try JSONDecoder().decode(LabReportCountResponse.self, from: data)
                return countResponse.count
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    // MARK: - Lab Report APIs
    func getLabReports(workspaceId: Int, token: String) async throws -> [LabReport] {
        let endpoint = "Get Lab Reports"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.labReportEndpoint)/workspace/\(workspaceId)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                let labReports = try JSONDecoder().decode([LabReport].self, from: data)
                return labReports
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    /// 获取单个实验室报告详情
    func getLabReportDetail(labReportId: Int, token: String) async throws -> LabReport {
        let endpoint = "Get Lab Report Detail"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.labReportEndpoint)/\(labReportId)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                let report = try JSONDecoder().decode(LabReport.self, from: data)
                return report
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    /// 更新实验室报告项目
    func updateLabReportItem(labReportItemId: Int, request: LabReportItemUpdateRequest, token: String) async throws -> LabReportItemUpdateResponse {
        let endpoint = "Update Lab Report Item"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.labReportItemEndpoint)/\(labReportItemId)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "PUT"
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let encoder = JSONEncoder()
        urlRequest.httpBody = try encoder.encode(request)
        
        logRequest(urlRequest, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                let response = try JSONDecoder().decode(LabReportItemUpdateResponse.self, from: data)
                return response
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    // MARK: - OCR Data Upload
    func uploadOCRData(workspaceId: Int, ocrDataArray: [OCRDataItem], token: String) async throws -> OCRDataUploadResponse {
        let endpoint = "Upload OCR Data"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.ocrDataEndpoint)/batch/\(workspaceId)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        let uploadRequest = OCRDataUploadRequest(ocrDataArray: ocrDataArray)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(uploadRequest)
        } catch {
            logError(error, endpoint: endpoint)
            throw NetworkError.networkError(error)
        }
        
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 || httpResponse.statusCode == 201 {
                let uploadResponse = try JSONDecoder().decode(OCRDataUploadResponse.self, from: data)
                return uploadResponse
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    // MARK: - Check Token API
    func checkToken(username: String, token: String) async throws -> TokenValidationResponse {
        let endpoint = "Check Token"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.checkTokenEndpoint)") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "token", value: token)
        ]
        
        guard let finalURL = components.url else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: finalURL)
        request.httpMethod = "GET"
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                let validationResponse = try JSONDecoder().decode(TokenValidationResponse.self, from: data)
                return validationResponse
            } else if httpResponse.statusCode == 400 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
    
    // MARK: - Check OCR Data Processing Status
    func checkOCRDataProcessingStatus(workspaceId: Int, ocrDataIds: [Int], token: String) async throws -> [LabReport] {
        let endpoint = "Check OCR Data Processing Status"
        let startTime = Date()
        
        guard let url = URL(string: "\(baseURL)\(Constants.API.labReportEndpoint)/workspace/\(workspaceId)/by-ocrdata") else {
            logError(NetworkError.invalidURL, endpoint: endpoint)
            throw NetworkError.invalidURL
        }
        
        let requestBody = ["ocrdataIds": ocrDataIds]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            logError(error, endpoint: endpoint)
            throw NetworkError.networkError(error)
        }
        
        logRequest(request, endpoint: endpoint)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let duration = Date().timeIntervalSince(startTime) * 1000
            
            guard let httpResponse = response as? HTTPURLResponse else {
                logError(NetworkError.invalidResponse, endpoint: endpoint)
                throw NetworkError.invalidResponse
            }
            
            logResponse(httpResponse, data: data, endpoint: endpoint, duration: duration)
            
            if httpResponse.statusCode == 200 {
                let labReports = try JSONDecoder().decode([LabReport].self, from: data)
                return labReports
            } else if httpResponse.statusCode == 401 {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.authenticationFailed(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            } else {
                let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                let error = NetworkError.serverError(errorResponse.error)
                logError(error, endpoint: endpoint)
                throw error
            }
        } catch {
            logError(error, endpoint: endpoint)
            throw error
        }
    }
}
