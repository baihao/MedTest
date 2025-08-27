import Foundation
import Combine

// 导入协议和模型
import Foundation

@MainActor
class LoginViewModel: ObservableObject {
    @Published var username = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isServerHealthy = false
    @Published var isLoggedIn = false
    
    private let networkService: NetworkServiceProtocol
    private let keychainHelper: KeychainHelperProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(networkService: NetworkServiceProtocol = NetworkService.shared,
         keychainHelper: KeychainHelperProtocol = KeychainHelper.shared) {
        self.networkService = networkService
        self.keychainHelper = keychainHelper
        
        // 检查是否已经登录
        checkLoginStatus()
    }
    
    // MARK: - Server Health Check
    func checkServerHealth() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let _ = try await networkService.checkHealth()
            isServerHealthy = true
        } catch {
            isServerHealthy = false
            errorMessage = "服务器连接失败: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    // MARK: - Login
    func login() async {
        guard !username.isEmpty && !password.isEmpty else {
            errorMessage = "请输入用户名和密码"
            return
        }
        
        guard isServerHealthy else {
            errorMessage = "服务器未启动，请检查服务器状态"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let loginResponse = try await networkService.login(username: username, password: password)

            // 先清除旧的认证数据
            try keychainHelper.clearAll()
            
            // 保存到Keychain
            try keychainHelper.saveString(loginResponse.username, forKey: Constants.Keychain.usernameKey)
            try keychainHelper.saveString(loginResponse.token, forKey: Constants.Keychain.tokenKey)
            
            isLoggedIn = true
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            isLoggedIn = false
        }
        
        isLoading = false
    }
    
    // MARK: - Logout
    func logout() {
        do {
            try keychainHelper.clearAll()
            isLoggedIn = false
            username = ""
            password = ""
            errorMessage = nil
        } catch {
            errorMessage = "注销失败: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Check Login Status
    private func checkLoginStatus() {
        let hasUsername = keychainHelper.itemExists(forKey: Constants.Keychain.usernameKey)
        let hasToken = keychainHelper.itemExists(forKey: Constants.Keychain.tokenKey)
        
        if hasUsername && hasToken {
            do {
                let savedUsername = try keychainHelper.retrieveString(forKey: Constants.Keychain.usernameKey)
                let savedToken = try keychainHelper.retrieveString(forKey: Constants.Keychain.tokenKey)
                
                // 调用 API 验证 token 是否有效
                Task {
                    await validateTokenAndSetLoginStatus(username: savedUsername, token: savedToken)
                }
            } catch {
                // 如果读取失败，清除所有数据
                try? keychainHelper.clearAll()
                isLoggedIn = false
            }
        } else {
            isLoggedIn = false
        }
    }
    
    // MARK: - Validate Token
    func validateTokenAndSetLoginStatus(username: String, token: String) async {
        do {
            let validationResponse = try await networkService.checkToken(username: username, token: token)
            
            if validationResponse.valid {
                // Token 有效，设置登录状态
                await MainActor.run {
                    self.username = username
                    self.isLoggedIn = true
                    self.errorMessage = nil
                }
            } else {
                // Token 无效，清除数据
                await MainActor.run {
                    try? self.keychainHelper.clearAll()
                    self.isLoggedIn = false
                    self.username = ""
                    self.password = ""
                    self.errorMessage = "登录已过期，请重新登录"
                }
            }
        } catch {
            // 验证失败，清除数据
            await MainActor.run {
                try? self.keychainHelper.clearAll()
                self.isLoggedIn = false
                self.username = ""
                self.password = ""
                self.errorMessage = "登录验证失败，请重新登录"
            }
        }
    }
    
    // MARK: - Validation
    var isFormValid: Bool {
        !username.isEmpty && !password.isEmpty && isServerHealthy
    }
    
    var loginButtonTitle: String {
        isLoading ? "登录中..." : "登录"
    }
    
    var loginButtonEnabled: Bool {
        isFormValid && !isLoading
    }
}
