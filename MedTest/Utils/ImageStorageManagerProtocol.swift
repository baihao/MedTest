import Foundation
import UIKit

protocol ImageStorageManagerProtocol {
    func getImage(for ocrdataId: Int) -> UIImage?
    func moveImageToTempDirectory(ocrdataId: Int) throws
}
