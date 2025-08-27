import Foundation
import Vision
import UIKit

class TextRecognizerHelper: TextRecognizerHelperProtocol {
    static let shared = TextRecognizerHelper()
    private init() {}
    
    /// 使用iOS Vision框架识别图片中的文字
    /// - Parameter image: 要识别的图片
    /// - Returns: OCR原始数据
    func recognizeText(in image: UIImage) async throws -> OCRPrimitiveResponse {
        guard let cgImage = image.cgImage else {
            throw TextRecognitionError.invalidImage
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: TextRecognitionError.recognitionFailed(error))
                    return
                }
                
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(throwing: TextRecognitionError.noTextFound)
                    return
                }
                
                let textResults = observations.compactMap { observation -> OCRTextResult? in
                    // 获取识别到的文字
                    guard let topCandidate = observation.topCandidates(1).first else {
                        return nil
                    }
                    
                    let text = topCandidate.string
                    
                    // 获取文字在图片中的位置
                    let boundingBox = observation.boundingBox
                    
                    // 将相对坐标转换为绝对坐标（以图片像素为单位）
            // 注意：Vision框架返回的坐标是相对于图片的，y轴从底部开始
            // 我们需要转换为左上角为原点的坐标系
            let imageSize = CGSize(width: cgImage.width, height: cgImage.height)
            let x = Int(boundingBox.origin.x * imageSize.width)
            let y = Int((1.0 - boundingBox.origin.y - boundingBox.height) * imageSize.height)
            
            return OCRTextResult(x: x, y: y, text: text)
                }
                
                let response = OCRPrimitiveResponse(
                    totalTextsFound: textResults.count,
                    textResults: textResults
                )
                
                continuation.resume(returning: response)
            }
            
            // 配置识别请求
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["zh-Hans", "en-US"] // 支持中文和英文
            
            // 创建处理请求的处理器
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            
            // 执行识别请求
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: TextRecognitionError.recognitionFailed(error))
            }
        }
    }
    
    /// 从图片数据识别文字
    /// - Parameter imageData: 图片数据
    /// - Returns: OCR原始数据
    func recognizeText(from imageData: Data) async throws -> OCRPrimitiveResponse {
        guard let image = UIImage(data: imageData) else {
            throw TextRecognitionError.invalidImage
        }
        
        return try await recognizeText(in: image)
    }
    
    /// 测试OCR功能（用于调试）
    /// - Parameter image: 测试图片
    /// - Returns: 识别结果的调试信息
    func testRecognition(in image: UIImage) async -> String {
        do {
            let result = try await recognizeText(in: image)
            var debugInfo = "OCR识别成功！\n"
            debugInfo += "总共识别到 \(result.totalTextsFound) 个文本\n\n"
            
            for (index, textResult) in result.textResults.enumerated() {
                debugInfo += "文本 \(index + 1):\n"
                debugInfo += "  内容: \(textResult.text)\n"
                debugInfo += "  位置: x=\(textResult.x), y=\(textResult.y)\n\n"
            }
            
            return debugInfo
        } catch {
            return "OCR识别失败: \(error.localizedDescription)"
        }
    }
}

// MARK: - Error Types
enum TextRecognitionError: Error, LocalizedError {
    case invalidImage
    case recognitionFailed(Error)
    case noTextFound
    case processingFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "无效的图片格式"
        case .recognitionFailed(let error):
            return "文字识别失败: \(error.localizedDescription)"
        case .noTextFound:
            return "未在图片中找到文字"
        case .processingFailed:
            return "图片处理失败"
        }
    }
}
