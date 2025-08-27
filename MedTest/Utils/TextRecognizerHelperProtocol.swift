import Foundation
import UIKit

protocol TextRecognizerHelperProtocol {
    func recognizeText(in image: UIImage) async throws -> OCRPrimitiveResponse
    func recognizeText(from imageData: Data) async throws -> OCRPrimitiveResponse
    func testRecognition(in image: UIImage) async -> String
}
