import Foundation
import UIKit

class ImageStorageManager: ImageStorageManagerProtocol {
    static let shared = ImageStorageManager()
    private init() {}
    
    // MARK: - 目录管理
    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }
    
    private var tempDirectory: URL {
        FileManager.default.temporaryDirectory
    }
    
    // MARK: - 图片存储
    
    /// 保存压缩后的图片到Documents目录（待核实状态）
    func saveCompressedImage(_ image: UIImage, ocrdataId: Int) throws -> String {
        // 1. 删除该ocrdataId的所有旧图片（无论时间戳）
        try deleteExistingImages(for: ocrdataId)
        
        // 2. 压缩图片（长边1024px）
        let compressedImage = compressImage(image, maxDimension: 1024)
        
        // 3. 生成文件名
        let fileName = "compressed_ocr_\(ocrdataId)_\(Date().timeIntervalSince1970).jpg"
        let filePath = documentsDirectory.appendingPathComponent(fileName)
        
        // 4. 保存图片
        guard let imageData = compressedImage.jpegData(compressionQuality: 0.8) else {
            throw ImageStorageError.compressionFailed
        }
        
        try imageData.write(to: filePath)
        
        // 5. 返回文件路径
        return filePath.path
    }
    
    /// 根据ocrdataId获取图片
    func getImage(for ocrdataId: Int) -> UIImage? {
        // 1. 先在Documents目录查找（待核实状态）
        if let image = findImageInDirectory(documentsDirectory, ocrdataId: ocrdataId) {
            return image
        }
        
        // 2. 再在tmp目录查找（已核实状态）
        if let image = findImageInDirectory(tempDirectory, ocrdataId: ocrdataId) {
            return image
        }
        
        return nil
    }
    
    /// 将图片从Documents目录移动到tmp目录（核实完成后）
    func moveImageToTempDirectory(ocrdataId: Int) throws {
        // 1. 在Documents目录查找图片
        let sourcePath = findImagePathInDirectory(documentsDirectory, ocrdataId: ocrdataId)
        
        guard let sourcePath = sourcePath else {
            throw ImageStorageError.imageNotFound
        }
        
        // 2. 生成目标路径（tmp目录）
        let fileName = "compressed_ocr_\(ocrdataId)_\(Date().timeIntervalSince1970).jpg"
        let destinationPath = tempDirectory.appendingPathComponent(fileName)
        
        // 3. 移动文件
        try FileManager.default.moveItem(atPath: sourcePath, toPath: destinationPath.path)
        
        print("图片已移动到tmp目录: \(destinationPath.path)")
    }
    
    /// 删除指定ocrdataId的所有图片
    func deleteImage(for ocrdataId: Int) throws {
        try deleteExistingImages(for: ocrdataId)
    }
    
    /// 清理过期的tmp目录图片
    func cleanupTempImages() {
        let fileManager = FileManager.default
        
        do {
            let tempFiles = try fileManager.contentsOfDirectory(at: tempDirectory, includingPropertiesForKeys: [.creationDateKey])
            
            let now = Date()
            let expirationInterval: TimeInterval = 24 * 60 * 60 // 24小时
            
            for fileURL in tempFiles {
                if fileURL.lastPathComponent.hasPrefix("compressed_ocr_") {
                    let attributes = try fileManager.attributesOfItem(atPath: fileURL.path)
                    if let creationDate = attributes[.creationDate] as? Date {
                        if now.timeIntervalSince(creationDate) > expirationInterval {
                            try? fileManager.removeItem(at: fileURL)
                            print("清理过期图片: \(fileURL.lastPathComponent)")
                        }
                    }
                }
            }
        } catch {
            print("清理tmp目录失败: \(error)")
        }
    }
    
    // MARK: - 私有方法
    
    /// 压缩图片
    private func compressImage(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let scale = min(maxDimension / image.size.width, maxDimension / image.size.height)
        
        if scale >= 1.0 {
            return image // 不需要压缩
        }
        
        let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let compressedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        print("压缩后图片尺寸: \(compressedImage?.size ?? .zero)")
        
        return compressedImage ?? image
    }
    
    /// 在指定目录中查找图片
    private func findImageInDirectory(_ directory: URL, ocrdataId: Int) -> UIImage? {
        guard let path = findImagePathInDirectory(directory, ocrdataId: ocrdataId) else {
            return nil
        }
        
        return UIImage(contentsOfFile: path)
    }
    
    /// 在指定目录中查找图片路径
    private func findImagePathInDirectory(_ directory: URL, ocrdataId: Int) -> String? {
        let fileManager = FileManager.default
        
        do {
            let files = try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            print("Searching for ocrdataId \(ocrdataId) in \(directory.path). Found files: \(files.map { $0.lastPathComponent })")
            
            for file in files {
                if file.lastPathComponent.hasPrefix("compressed_ocr_\(ocrdataId)_") {
                    let path = directory.appendingPathComponent(file.lastPathComponent).path
                    print("Found matching file: \(path)")
                    return path
                }
            }
        } catch {
            print("查找图片失败: \(error)")
        }
        
        print("No matching file found for ocrdataId \(ocrdataId) in \(directory.path)")
        return nil
    }
    
    /// 删除指定ocrdataId的所有图片
    private func deleteExistingImages(for ocrdataId: Int) throws {
        let fileManager = FileManager.default
        
        // 1. 删除Documents目录中的所有匹配图片
        let documentsImages = findAllImagePaths(for: ocrdataId, in: documentsDirectory)
        for imagePath in documentsImages {
            try fileManager.removeItem(at: imagePath)
            print("删除Documents目录中的图片: \(imagePath.lastPathComponent)")
        }
        
        // 2. 删除tmp目录中的所有匹配图片
        let tempImages = findAllImagePaths(for: ocrdataId, in: tempDirectory)
        for imagePath in tempImages {
            try fileManager.removeItem(at: imagePath)
            print("删除tmp目录中的图片: \(imagePath.lastPathComponent)")
        }
    }
    
    /// 在指定目录中查找指定ocrdataId的所有图片路径
    private func findAllImagePaths(for ocrdataId: Int, in directory: URL) -> [URL] {
        let fileManager = FileManager.default
        
        do {
            let files = try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            let pattern = "compressed_ocr_\(ocrdataId)_"
            
            return files.filter { file in
                file.lastPathComponent.hasPrefix(pattern) && file.lastPathComponent.hasSuffix(".jpg")
            }
        } catch {
            print("查找图片失败: \(error)")
            return []
        }
    }
}

// MARK: - Error Types
enum ImageStorageError: Error, LocalizedError {
    case compressionFailed
    case saveFailed
    case imageNotFound
    case moveFailed
    
    var errorDescription: String? {
        switch self {
        case .compressionFailed:
            return "图片压缩失败"
        case .saveFailed:
            return "图片保存失败"
        case .imageNotFound:
            return "图片不存在"
        case .moveFailed:
            return "图片移动失败"
        }
    }
}
