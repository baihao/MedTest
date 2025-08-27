import Foundation
import UIKit
@testable import MedTest

class MockTextRecognizerHelper: TextRecognizerHelperProtocol {
    var mockOCRPrimitiveResponse: OCRPrimitiveResponse?
    var mockError: Error?
    var recognizeTextCallCount = 0
    
    func reset() {
        mockOCRPrimitiveResponse = nil
        mockError = nil
        recognizeTextCallCount = 0
    }
    
    func recognizeText(in image: UIImage) async throws -> OCRPrimitiveResponse {
        recognizeTextCallCount += 1
        
        if let error = mockError {
            throw error
        }
        
        return mockOCRPrimitiveResponse ?? OCRPrimitiveResponse(
            totalTextsFound: 2,
            textResults: [
                OCRTextResult(x: 100, y: 200, text: "白细胞计数"),
                OCRTextResult(x: 300, y: 200, text: "5.2")
            ]
        )
    }
    
    func recognizeText(from imageData: Data) async throws -> OCRPrimitiveResponse {
        recognizeTextCallCount += 1
        
        if let error = mockError {
            throw error
        }
        
        return mockOCRPrimitiveResponse ?? OCRPrimitiveResponse(
            totalTextsFound: 2,
            textResults: [
                OCRTextResult(x: 100, y: 200, text: "白细胞计数"),
                OCRTextResult(x: 300, y: 200, text: "5.2")
            ]
        )
    }
    
    func testRecognition(in image: UIImage) async -> String {
        return "Mock OCR Result"
    }
}
