import Foundation

// MARK: - OCR Text Result
struct OCRTextResult: Codable {
    let x: Int
    let y: Int
    let text: String
}

// MARK: - OCR Primitive Response
struct OCRPrimitiveResponse: Codable {
    let totalTextsFound: Int
    let textResults: [OCRTextResult]
}

// MARK: - OCR Data Upload Request
struct OCRDataUploadRequest: Codable {
    let ocrDataArray: [OCRDataItem]
}

struct OCRDataItem: Codable {
    let reportImage: String
    let ocrPrimitive: String // JSON string of OCRPrimitiveResponse
}

// MARK: - OCR Data Upload Response
struct OCRDataUploadResponse: Codable {
    let success: Bool
    let message: String
    let data: OCRDataUploadResponseData
}

struct OCRDataUploadResponseData: Codable {
    let createdCount: Int
    let workspaceId: Int
    let workspaceName: String
    let ocrData: [OCRDataInfo]
}

struct OCRDataInfo: Codable {
    let id: Int
    let reportImage: String
    let workspaceId: Int
    let createdAt: String
    let updatedAt: String
}

// MARK: - Processing Lab Report (for display)
struct ProcessingLabReport: Identifiable {
    let id = UUID()
    let ocrDataId: Int
    let reportImage: String
    let createdAt: Date
    let isProcessing: Bool = true
}
