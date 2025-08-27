import Foundation

// MARK: - Login Request/Response Models
struct LoginRequest: Codable {
    let username: String
    let password: String
}

struct LoginResponse: Codable {
    let username: String
    let token: String
}

// MARK: - Token Validation Response Model
struct TokenValidationResponse: Codable {
    let valid: Bool
    let username: String
    let expiresAt: Int
}

// MARK: - Error Response Model
struct ErrorResponse: Codable {
    let error: String
}

// MARK: - Lab Report Count Response Model
struct LabReportCountResponse: Codable {
    let count: Int
}
