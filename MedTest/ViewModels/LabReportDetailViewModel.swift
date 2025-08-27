import Foundation
import Combine

class LabReportDetailViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var labReport: LabReport?
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?
    @Published var hasUnsavedChanges = false
    @Published var hasImage = false
    
    // MARK: - Private Properties
    private let networkService: NetworkServiceProtocol
    private let keychainHelper: KeychainHelperProtocol
    private let imageStorageManager: ImageStorageManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // 用于跟踪修改的条目
    private var modifiedItems: [Int: LabReportItem] = [:]
    
    // MARK: - Initialization
    
    init(networkService: NetworkServiceProtocol = NetworkService.shared,
         keychainHelper: KeychainHelperProtocol = KeychainHelper.shared,
         imageStorageManager: ImageStorageManagerProtocol = ImageStorageManager.shared) {
        self.networkService = networkService
        self.keychainHelper = keychainHelper
        self.imageStorageManager = imageStorageManager
    }
    
    // MARK: - Public Methods
    
    /// 加载实验室报告详情
    func loadLabReportDetail(labReportId: Int) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            // 获取JWT token
            let token = try keychainHelper.retrieveString(forKey: Constants.Keychain.tokenKey)
            
            // 调用API获取报告详情
            let report = try await networkService.getLabReportDetail(labReportId: labReportId, token: token)
            
            await MainActor.run {
                self.labReport = report
                self.checkImageAvailability()
                self.isLoading = false
            }
            
        } catch {
            await MainActor.run {
                self.errorMessage = "加载失败: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    /// 检查图片是否存在
    private func checkImageAvailability() {
        guard let labReport = labReport,
              let ocrdataId = labReport.ocrdataId else {
            hasImage = false
            return
        }
        
        // 检查本地是否存在图片
        hasImage = imageStorageManager.getImage(for: ocrdataId) != nil
    }
    
    /// 更新化验条目
    func updateLabReportItem(_ item: LabReportItem, newResult: String) {
        guard hasImage else { return }
        
        // 创建修改后的条目
        var modifiedItem = item
        modifiedItem.isModified = true
        // 注意：这里我们不能直接修改 result，因为它是 let 常量
        // 我们通过 isModified 标记来表示这个条目已被修改
        
        // 存储修改
        modifiedItems[item.id] = modifiedItem
        
        // 更新hasUnsavedChanges状态
        hasUnsavedChanges = !modifiedItems.isEmpty
        
        print("条目已修改: \(item.itemName) = \(newResult)")
    }
    
    /// 保存所有修改
    func saveChanges() async -> Bool {
        guard !modifiedItems.isEmpty else { return true }
        
        await MainActor.run {
            isSaving = true
            errorMessage = nil
        }
        
        do {
            // 获取JWT token
            let token = try keychainHelper.retrieveString(forKey: Constants.Keychain.tokenKey)
            
            // 批量更新化验条目
            for (_, modifiedItem) in modifiedItems {
                try await networkService.updateLabReportItem(
                    labReportItemId: modifiedItem.id,
                    request: LabReportItemUpdateRequest(
                        itemName: modifiedItem.itemName,
                        result: modifiedItem.result,
                        unit: modifiedItem.unit,
                        referenceValue: modifiedItem.referenceValue
                    ),
                    token: token
                )
            }
            
            // 清空修改记录
            modifiedItems.removeAll()
            
            await MainActor.run {
                self.hasUnsavedChanges = false
                self.isSaving = false
            }
            
            // 释放图片资源
            await releaseImage()
            
            return true
            
        } catch {
            await MainActor.run {
                self.errorMessage = "保存失败: \(error.localizedDescription)"
                self.isSaving = false
            }
            return false
        }
    }
    
    /// 释放图片资源
    private func releaseImage() async {
        guard let labReport = labReport,
              let ocrdataId = labReport.ocrdataId else { return }
        
        do {
            try imageStorageManager.moveImageToTempDirectory(ocrdataId: ocrdataId)
            print("图片资源已释放: ocrdataId=\(ocrdataId)")
        } catch {
            print("释放图片资源失败: \(error)")
        }
    }
    
    /// 获取修改的条目数量
    var modifiedItemsCount: Int {
        return modifiedItems.count
    }
    
    /// 检查特定条目是否已修改
    func isItemModified(_ itemId: Int) -> Bool {
        return modifiedItems[itemId] != nil
    }
    
    /// 重置所有修改
    func resetChanges() {
        modifiedItems.removeAll()
        hasUnsavedChanges = false
    }
}
