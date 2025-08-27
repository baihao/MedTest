import Foundation
import UIKit
@testable import MedTest

class MockImageStorageManager: ImageStorageManagerProtocol {
    var mockImages: [Int: UIImage] = [:]
    var mockError: Error?
    var getImageCallCount = 0
    var moveImageCallCount = 0
    
    func reset() {
        mockImages.removeAll()
        mockError = nil
        getImageCallCount = 0
        moveImageCallCount = 0
    }
    
    func getImage(for ocrdataId: Int) -> UIImage? {
        getImageCallCount += 1
        return mockImages[ocrdataId]
    }
    
    func moveImageToTempDirectory(ocrdataId: Int) throws {
        moveImageCallCount += 1
        if let error = mockError {
            throw error
        }
    }
}
