import Foundation

struct LabReportItem: Codable, Identifiable {
    let id: Int
    let labReportId: Int
    let itemName: String
    let result: String
    let unit: String
    let referenceValue: String
    let createdAt: String
    let updatedAt: String
    
    // 用于编辑的临时属性
    var isModified: Bool = false
    var originalResult: String { result }
    
    enum CodingKeys: String, CodingKey {
        case id
        case labReportId
        case itemName
        case result
        case unit
        case referenceValue
        case createdAt
        case updatedAt
    }
    
    // MARK: - Test Helper Initializer
    /// 用于测试的便利初始化器
    init(id: Int, labReportId: Int, itemName: String, result: String, unit: String, referenceValue: String, createdAt: String, updatedAt: String) {
        self.id = id
        self.labReportId = labReportId
        self.itemName = itemName
        self.result = result
        self.unit = unit
        self.referenceValue = referenceValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - 更新请求模型
struct LabReportItemUpdateRequest: Codable {
    let itemName: String
    let result: String
    let unit: String
    let referenceValue: String
}

// MARK: - 更新响应模型
struct LabReportItemUpdateResponse: Codable {
    let success: Bool
    let message: String
    let data: LabReportItemUpdateResponseData
}

struct LabReportItemUpdateResponseData: Codable {
    let id: Int
    let labReportId: Int
    let itemName: String
    let result: String
    let unit: String
    let referenceValue: String
    let updatedAt: String
    
    // MARK: - Test Helper Initializer
    /// 用于测试的便利初始化器
    init(id: Int, labReportId: Int, itemName: String, result: String, unit: String, referenceValue: String, updatedAt: String) {
        self.id = id
        self.labReportId = labReportId
        self.itemName = itemName
        self.result = result
        self.unit = unit
        self.referenceValue = referenceValue
        self.updatedAt = updatedAt
    }
}
