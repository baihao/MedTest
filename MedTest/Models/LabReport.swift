import Foundation

// MARK: - LabReport Model
struct LabReport: Codable, Identifiable {
    let id: Int
    let patient: String
    let reportTime: Date
    let doctor: String
    let reportImage: String
    let hospital: String
    let workspaceId: Int
    let ocrdataId: Int?
    let createdAt: Date
    let updatedAt: Date
    let items: [LabReportItem]?
    
    // 自定义解码器，处理日期格式
    enum CodingKeys: String, CodingKey {
        case id, patient, reportTime, doctor, reportImage, hospital, workspaceId, ocrdataId, createdAt, updatedAt, items
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(Int.self, forKey: .id)
        patient = try container.decode(String.self, forKey: .patient)
        doctor = try container.decode(String.self, forKey: .doctor)
        reportImage = try container.decode(String.self, forKey: .reportImage)
        hospital = try container.decode(String.self, forKey: .hospital)
        workspaceId = try container.decode(Int.self, forKey: .workspaceId)
        ocrdataId = try container.decodeIfPresent(Int.self, forKey: .ocrdataId)
        
        // 处理日期格式
        let reportTimeString = try container.decode(String.self, forKey: .reportTime)
        let createdAtString = try container.decode(String.self, forKey: .createdAt)
        let updatedAtString = try container.decode(String.self, forKey: .updatedAt)
        
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let reportDate = dateFormatter.date(from: reportTimeString) {
            reportTime = reportDate
        } else {
            // 尝试其他日期格式
            let fallbackFormatter = DateFormatter()
            fallbackFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
            reportTime = fallbackFormatter.date(from: reportTimeString) ?? Date()
        }
        
        if let createdDate = dateFormatter.date(from: createdAtString) {
            createdAt = createdDate
        } else {
            let fallbackFormatter = DateFormatter()
            fallbackFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
            createdAt = fallbackFormatter.date(from: createdAtString) ?? Date()
        }
        
        if let updatedDate = dateFormatter.date(from: updatedAtString) {
            updatedAt = updatedDate
        } else {
            let fallbackFormatter = DateFormatter()
            fallbackFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
            updatedAt = fallbackFormatter.date(from: updatedAtString) ?? Date()
        }
        
        // 处理化验条目
        items = try container.decodeIfPresent([LabReportItem].self, forKey: .items)
    }
    
    // MARK: - Test Helper Initializer
    
    /// 用于测试的便利初始化器
    init(id: Int, patient: String, reportTime: Date, doctor: String, reportImage: String, hospital: String, workspaceId: Int, ocrdataId: Int?, createdAt: Date, updatedAt: Date, items: [LabReportItem]?) {
        self.id = id
        self.patient = patient
        self.reportTime = reportTime
        self.doctor = doctor
        self.reportImage = reportImage
        self.hospital = hospital
        self.workspaceId = workspaceId
        self.ocrdataId = ocrdataId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.items = items
    }
}
