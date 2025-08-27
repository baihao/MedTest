import Foundation
import Combine

@MainActor
class WorkspaceListViewModel: ObservableObject {
    @Published var workspaces: [Workspace] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isRefreshing = false
    
    private let networkService: NetworkServiceProtocol
    private let keychainHelper: KeychainHelperProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(networkService: NetworkServiceProtocol = NetworkService.shared,
         keychainHelper: KeychainHelperProtocol = KeychainHelper.shared) {
        self.networkService = networkService
        self.keychainHelper = keychainHelper
    }
    
    // MARK: - Load Workspaces
    func loadWorkspaces() async {
        guard let token = try? keychainHelper.retrieveString(forKey: Constants.Keychain.tokenKey) else {
            errorMessage = "未找到登录令牌"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            var workspaces = try await networkService.getWorkspaces(token: token)
            
            // 获取每个工作空间的报告数量
            for i in 0..<workspaces.count {
                do {
                    let reportCount = try await networkService.getLabReportCount(workspaceId: workspaces[i].id, token: token)
                    workspaces[i].reportCount = reportCount
                } catch {
                    workspaces[i].reportCount = 0
                }
            }
            
            self.workspaces = workspaces
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // MARK: - Create Workspace
    func createWorkspace(name: String) async -> Bool {
        guard let token = try? keychainHelper.retrieveString(forKey: Constants.Keychain.tokenKey) else {
            errorMessage = "未找到登录令牌"
            return false
        }
        
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "工作空间名称不能为空"
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let createResponse = try await networkService.createWorkspace(name: name, token: token)
            
            // 创建新的工作空间对象
            var newWorkspace = Workspace(
                id: createResponse.id,
                name: createResponse.name,
                userId: createResponse.userId,
                createdAt: createResponse.createdAt,
                updatedAt: createResponse.updatedAt,
                reportCount: 0
            )
            
            // 添加到列表开头
            workspaces.insert(newWorkspace, at: 0)
            
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }
    
    // MARK: - Delete Workspace
    func deleteWorkspace(at indexSet: IndexSet) async {
        guard let index = indexSet.first else {
            errorMessage = "删除失败：无效的索引"
            return
        }
        
        guard index >= 0 && index < workspaces.count else {
            errorMessage = "删除失败：索引越界"
            return
        }
        
        guard let token = try? keychainHelper.retrieveString(forKey: Constants.Keychain.tokenKey) else {
            errorMessage = "删除失败：未找到登录令牌"
            return
        }
        
        let workspace = workspaces[index]
        
        do {
            _ = try await networkService.deleteWorkspace(workspaceId: workspace.id, token: token)
            
            // 从列表中移除
            workspaces.remove(at: index)
        } catch {
            errorMessage = "删除失败：\(error.localizedDescription)"
        }
    }
    
    // MARK: - Refresh
    func refresh() async {
        isRefreshing = true
        await loadWorkspaces()
        isRefreshing = false
    }
    
    // MARK: - Logout
    func logout() {
        do {
            try keychainHelper.clearAll()
        } catch {
            errorMessage = "注销失败：\(error.localizedDescription)"
        }
    }
    
    // MARK: - Computed Properties
    var hasWorkspaces: Bool {
        !workspaces.isEmpty
    }
    
    var workspaceCount: Int {
        workspaces.count
    }
}
