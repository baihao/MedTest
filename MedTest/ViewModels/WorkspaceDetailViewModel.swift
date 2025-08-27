import Foundation
import Combine

// 导入所需的模型和服务

@MainActor
class WorkspaceDetailViewModel: ObservableObject {
    @Published var labReports: [LabReport] = []
    @Published var processingReports: [ProcessingLabReport] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isRefreshing = false
    
    private let networkService: NetworkServiceProtocol
    private let keychainHelper: KeychainHelperProtocol
    private let textRecognizerHelper: TextRecognizerHelperProtocol
    
    // MARK: - Initialization
    
    init(networkService: NetworkServiceProtocol = NetworkService.shared,
         keychainHelper: KeychainHelperProtocol = KeychainHelper.shared,
         textRecognizerHelper: TextRecognizerHelperProtocol = TextRecognizerHelper.shared) {
        self.networkService = networkService
        self.keychainHelper = keychainHelper
        self.textRecognizerHelper = textRecognizerHelper
    }
    
    // MARK: - Public Methods
    
    /// 加载实验室报告数据
    func loadLabReports(workspaceId: Int) async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let token = try keychainHelper.retrieveString(forKey: Constants.Keychain.tokenKey)
            let reports = try await networkService.getLabReports(workspaceId: workspaceId, token: token)
            labReports = reports
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    /// 刷新数据
    func refresh(workspaceId: Int) async {
        isRefreshing = true
        await loadLabReports(workspaceId: workspaceId)
        isRefreshing = false
    }
    
    /// 清除数据
    func clearData() {
        labReports.removeAll()
        processingReports.removeAll()
        errorMessage = nil
    }
    
    /// 添加处理中的报告
    func addProcessingReport(ocrDataId: Int, reportImage: String) {
        let processingReport = ProcessingLabReport(
            ocrDataId: ocrDataId,
            reportImage: reportImage,
            createdAt: Date()
        )
        processingReports.insert(processingReport, at: 0) // 插入到顶部
    }
    
    /// 上传OCR数据
    func uploadOCRData(workspaceId: Int, imageData: Data) async throws -> OCRDataUploadResponse {
        // 使用iOS Vision框架进行真实的OCR识别
        let ocrPrimitive = try await textRecognizerHelper.recognizeText(from: imageData)

        // 将OCR结果转换为JSON字符串
        let ocrPrimitiveJson = try JSONEncoder().encode(ocrPrimitive)
        let ocrPrimitiveString = String(data: ocrPrimitiveJson, encoding: .utf8) ?? ""

        // 打印OCR结果
        print("OCR结果: \(ocrPrimitiveString)")
        
        // 生成图片文件名
        let imageFileName = "report_\(Date().timeIntervalSince1970).jpg"
        
        let ocrDataItem = OCRDataItem(
            reportImage: imageFileName,
            ocrPrimitive: ocrPrimitiveString
        )
        
        let token = try keychainHelper.retrieveString(forKey: Constants.Keychain.tokenKey)
        let response = try await networkService.uploadOCRData(
            workspaceId: workspaceId,
            ocrDataArray: [ocrDataItem],
            token: token
        )
        
        return response
    }
    
    /// 检查OCR数据处理状态
    func checkOCRDataProcessingStatus(workspaceId: Int) async {
        guard !processingReports.isEmpty else { return }
        
        do {
            let token = try keychainHelper.retrieveString(forKey: Constants.Keychain.tokenKey)
            
            // 获取所有待处理的ocrDataId
            let ocrDataIds = processingReports.map { $0.ocrDataId }
            
            // 调用API检查处理状态
            let completedReports = try await networkService.checkOCRDataProcessingStatus(
                workspaceId: workspaceId,
                ocrDataIds: ocrDataIds,
                token: token
            )
            
            // 处理已完成的报告
            await processCompletedReports(completedReports, workspaceId: workspaceId)
            
        } catch {
            print("检查OCR数据处理状态失败: \(error.localizedDescription)")
        }
    }
    
    /// 处理已完成的报告
    @MainActor
    private func processCompletedReports(_ completedReports: [LabReport], workspaceId: Int) {
        // 找出已完成的OCR数据ID
        let completedOCRDataIds = Set(completedReports.compactMap { $0.ocrdataId })
        
        // 移除已完成的处理中报告
        processingReports.removeAll { processingReport in
            completedOCRDataIds.contains(processingReport.ocrDataId)
        }
        
        // 添加新完成的报告到labReports列表顶部
        for completedReport in completedReports {
            if !labReports.contains(where: { $0.id == completedReport.id }) {
                labReports.insert(completedReport, at: 0)
            }
        }
        
        print("处理完成: 移除了 \(completedOCRDataIds.count) 个处理中的报告，添加了 \(completedReports.count) 个新完成的报告")
    }
}
