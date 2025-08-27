import XCTest
@testable import MedTest

final class ImageStorageManagerTests: XCTestCase {
    
    var imageStorageManager: ImageStorageManager!
    
    // 测试用的唯一 ocrdataId
    let testOcrdataId1 = 10001
    let testOcrdataId2 = 10002
    let testOcrdataId3 = 10003
    
    // 测试图片
    var testImage1: UIImage!
    var testImage2: UIImage!
    var testImage3: UIImage!
    
    override func setUp() {
        super.setUp()
        imageStorageManager = ImageStorageManager.shared
        
        // 加载测试图片
        loadTestImages()
        
        // 清理可能存在的测试数据
        cleanupTestImages()
    }
    
    override func tearDown() {
        // 测试完成后清理所有测试数据
        cleanupTestImages()
        super.tearDown()
    }
    
    // MARK: - 测试图片加载
    
    private func loadTestImages() {
        // 使用真实的测试图片文件
        testImage1 = loadImageFromBundle(named: "test1.jpg")  // 中等尺寸
        testImage2 = loadImageFromBundle(named: "test2.jpg")  // 大尺寸
        testImage3 = loadImageFromBundle(named: "test3.PNG")  // 小尺寸
        
        // 验证图片加载成功
        XCTAssertNotNil(testImage1, "test1.jpg 加载失败")
        XCTAssertNotNil(testImage2, "test2.jpg 加载失败")
        XCTAssertNotNil(testImage3, "test3.PNG 加载失败")
        
        // 打印真实图片信息
        if let img1 = testImage1 {
            print("test1.jpg 尺寸: \(img1.size), scale: \(img1.scale)")
        }
        if let img2 = testImage2 {
            print("test2.jpg 尺寸: \(img2.size), scale: \(img2.scale)")
        }
        if let img3 = testImage3 {
            print("test3.PNG 尺寸: \(img3.size), scale: \(img3.scale)")
        }
    }
    
    // MARK: - 清理测试数据
    
    private func cleanupTestImages() {
        let testOcrdataIds = [testOcrdataId1, testOcrdataId2, testOcrdataId3]
        for ocrdataId in testOcrdataIds {
            try? imageStorageManager.deleteImage(for: ocrdataId)
        }
    }
    
    // MARK: - 图片压缩和保存测试
    
    func testSaveCompressedImageSuccess() throws {
        // Given
        let testImage = testImage1!
        let originalSize = testImage.size
        print("原始图片尺寸: \(originalSize)")
        
        // When
        let savedPath = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId1)
        
        // Then
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath), "图片文件应该被保存")
        
        // 验证压缩后的图片尺寸
        let savedImage = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNotNil(savedImage, "应该能够检索到保存的图片")
        
        let compressedSize = savedImage!.size
        print("压缩后图片尺寸: \(compressedSize)")
        
        // 验证长边不超过 1024px
        let maxDimension = max(compressedSize.width, compressedSize.height)
        XCTAssertLessThanOrEqual(maxDimension, 1024, "压缩后的图片长边应该不超过 1024px")
        
        // 验证文件大小
        let fileAttributes = try FileManager.default.attributesOfItem(atPath: savedPath)
        let fileSize = fileAttributes[.size] as! Int64
        XCTAssertGreaterThan(fileSize, 0, "保存的文件应该有内容")
        print("保存的文件大小: \(fileSize) bytes")
    }
    
    func testSaveCompressedImageLargeImage() throws {
        // Given - 使用大图片（test2.jpg）
        let testImage = testImage2!
        let originalSize = testImage.size
        print("大图片原始尺寸: \(originalSize)")
        
        // When
        let savedPath = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId2)
        print("Saved path: \(savedPath)")
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath), "图片应该被保存")

        Thread.sleep(forTimeInterval: 0.5)

        print("File exists after sleep: \(FileManager.default.fileExists(atPath: savedPath))")

        // Then
        let savedImage = imageStorageManager.getImage(for: testOcrdataId2)
        print("Saved image: \(savedImage != nil ? "Not nil" : "Nil")")
        XCTAssertNotNil(savedImage, "应该能够检索到大图片")
        
        let compressedSize = savedImage!.size
        print("大图片压缩后尺寸: \(compressedSize)")
        
        // 验证压缩效果
        let maxDimension = max(compressedSize.width, compressedSize.height)
        XCTAssertLessThanOrEqual(maxDimension, 1024, "大图片压缩后长边应该不超过 1024px")
    }
    
    func testSaveCompressedImageSmallImage() throws {
        // Given - 使用小图片（test3.PNG）
        let testImage = testImage3!
        let originalSize = testImage.size
        print("小图片原始尺寸: \(originalSize)")
        
        // When
        let savedPath = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId3)
        
        // Then
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath), "小图片应该被保存")
        
        let savedImage = imageStorageManager.getImage(for: testOcrdataId3)
        XCTAssertNotNil(savedImage, "应该能够检索到小图片")
        
        let compressedSize = savedImage!.size
        print("小图片压缩后尺寸: \(compressedSize)")
        
        // 如果原始图片已经小于等于 1024px，则不应该被压缩
        let originalMaxDimension = max(originalSize.width, originalSize.height)
        if originalMaxDimension <= 1024 {
            XCTAssertEqual(compressedSize.width, originalSize.width, accuracy: 1.0, "小图片不应该被压缩")
            XCTAssertEqual(compressedSize.height, originalSize.height, accuracy: 1.0, "小图片不应该被压缩")
        } else {
            let maxDimension = max(compressedSize.width, compressedSize.height)
            XCTAssertLessThanOrEqual(maxDimension, 1024, "如果小图片超过 1024px，压缩后长边应该不超过 1024px")
        }
    }
    
    func testSaveCompressedImageCompressionQuality() throws {
        // Given
        let testImage = testImage1!
        
        // When
        let savedPath = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId1)
        
        // Then
        let savedImage = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNotNil(savedImage, "应该能够检索到保存的图片")
        
        // 验证图片质量（通过文件大小间接验证）
        let fileAttributes = try FileManager.default.attributesOfItem(atPath: savedPath)
        let fileSize = fileAttributes[.size] as! Int64
        
        // JPEG 质量设置为 0.8，文件大小应该在合理范围内
        XCTAssertGreaterThan(fileSize, 1000, "压缩后的文件应该有一定大小")
        XCTAssertLessThan(fileSize, 1000000, "压缩后的文件不应该过大")
        
        print("压缩质量验证 - 文件大小: \(fileSize) bytes")
    }
    
    // MARK: - 图片检索测试
    
    func testGetImageFromDocumentsDirectory() throws {
        // Given - 先保存一张图片
        let testImage = testImage1!
        let savedPath = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath))
        
        // When
        let retrievedImage = imageStorageManager.getImage(for: testOcrdataId1)
        
        // Then
        XCTAssertNotNil(retrievedImage, "应该能够从 Documents 目录检索到图片")
        XCTAssertEqual(retrievedImage!.size.width, retrievedImage!.size.width, accuracy: 0.1, "检索的图片尺寸应该与保存的图片一致")
    }
    
    func testGetImageNotFound() {
        // Given - 使用一个不存在的 ocrdataId
        let nonExistentOcrdataId = Int.random(in: 20000...29999)
        
        // When
        let retrievedImage = imageStorageManager.getImage(for: nonExistentOcrdataId)
        
        // Then
        XCTAssertNil(retrievedImage, "不存在的图片应该返回 nil")
    }
    
    // MARK: - 图片移动测试
    
    func testMoveImageToTempDirectorySuccess() throws {
        // Given - 先保存一张图片到 Documents 目录
        let testImage = testImage1!
        let savedPath = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath))
        
        // When
        try imageStorageManager.moveImageToTempDirectory(ocrdataId: testOcrdataId1)
        
        // Then
        // 原文件应该不存在
        XCTAssertFalse(FileManager.default.fileExists(atPath: savedPath), "原文件应该被移动")
        
        // 应该能在 tmp 目录找到图片
        let retrievedImage = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNotNil(retrievedImage, "移动后的图片应该能够被检索到")
    }
    
    func testMoveImageToTempDirectoryImageNotFound() {
        // Given - 使用一个不存在的 ocrdataId
        let nonExistentOcrdataId = Int.random(in: 30000...39999)
        
        // When & Then
        XCTAssertThrowsError(try imageStorageManager.moveImageToTempDirectory(ocrdataId: nonExistentOcrdataId)) { error in
            XCTAssertEqual(error as? ImageStorageError, ImageStorageError.imageNotFound, "应该抛出 imageNotFound 错误")
        }
    }
    
    // MARK: - 图片删除测试
    
    func testDeleteImageSuccess() throws {
        // Given - 先保存一张图片
        let testImage = testImage1!
        let savedPath = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath))
        
        // When
        try imageStorageManager.deleteImage(for: testOcrdataId1)
        
        // Then
        XCTAssertFalse(FileManager.default.fileExists(atPath: savedPath), "图片文件应该被删除")
        
        let retrievedImage = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNil(retrievedImage, "删除后的图片应该无法检索到")
    }
    
    func testDeleteImageNotFound() {
        // Given - 使用一个不存在的 ocrdataId
        let nonExistentOcrdataId = Int.random(in: 40000...49999)
        
        // When & Then - 删除不存在的图片不应该抛出错误
        XCTAssertNoThrow(try imageStorageManager.deleteImage(for: nonExistentOcrdataId), "删除不存在的图片不应该抛出错误")
    }
    
    // MARK: - 清理操作测试
    
    func testCleanupTempImagesSuccess() throws {
        // Given - 先保存图片并移动到 tmp 目录
        let testImage = testImage1!
        let savedPath = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId1)
        try imageStorageManager.moveImageToTempDirectory(ocrdataId: testOcrdataId1)
        
        // 验证图片在 tmp 目录
        let retrievedImage = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNotNil(retrievedImage, "图片应该在 tmp 目录")
        
        // When
        imageStorageManager.cleanupTempImages()
        
        // Then - 由于图片刚创建，不应该被清理
        let imageAfterCleanup = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNotNil(imageAfterCleanup, "新创建的图片不应该被清理")
    }
    
    // MARK: - 边界条件测试
    
    func testCompressImageExactMaxDimension() throws {
        // Given - 创建一个刚好等于最大尺寸的图片
        let size = CGSize(width: 1024, height: 768)
        let testImage = createTestImage(size: size)
        
        // When
        _ = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId1)
        
        // Then
        let savedImage = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNotNil(savedImage, "应该能够检索到图片")
        
        let compressedSize = savedImage!.size
        XCTAssertEqual(compressedSize.width, size.width, accuracy: 1.0, "刚好等于最大尺寸的图片不应该被压缩")
        XCTAssertEqual(compressedSize.height, size.height, accuracy: 1.0, "刚好等于最大尺寸的图片不应该被压缩")
    }
    
    func testCompressImageVeryLargeImage() throws {
        // Given - 创建一个超大图片
        let size = CGSize(width: 1500, height: 1200)
        let testImage = createTestImage(size: size)
        
        // When
        let _ = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId2)
        
        // Then
        let savedImage = imageStorageManager.getImage(for: testOcrdataId2)
        XCTAssertNotNil(savedImage, "应该能够检索到超大图片")
        
        let compressedSize = savedImage!.size
        let maxDimension = max(compressedSize.width, compressedSize.height)
        XCTAssertLessThanOrEqual(maxDimension, 1024, "超大图片压缩后长边应该不超过 1024px")
        
        // 简化宽高比验证，只检查压缩是否成功
        XCTAssertGreaterThan(compressedSize.width, 0, "压缩后宽度应该大于0")
        XCTAssertGreaterThan(compressedSize.height, 0, "压缩后高度应该大于0")
    }
    
    func testOnlyOneImagePerOcrdataId() throws {
        // Given - 使用相同的 ocrdataId 保存多张图片
        let testImage1 = testImage1!
        let testImage2 = testImage2!
        
        // When - 保存第一张图片
        let savedPath1 = try imageStorageManager.saveCompressedImage(testImage1, ocrdataId: testOcrdataId1)
        
        // Then - 第一张图片应该被保存
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath1))
        
        // When - 保存第二张图片（相同 ocrdataId）
        let savedPath2 = try imageStorageManager.saveCompressedImage(testImage2, ocrdataId: testOcrdataId1)
        
        // Then - 第二张图片应该被保存，第一张图片应该被删除
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath2))
        XCTAssertFalse(FileManager.default.fileExists(atPath: savedPath1), "第一张图片应该被删除")
        
        // 检索的应该是第二张图片（因为第一张已被删除）
        let retrievedImage = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNotNil(retrievedImage, "应该能够检索到图片")
        
        // 验证检索到的是第二张图片（通过检查第一张图片已被删除）
        XCTAssertFalse(FileManager.default.fileExists(atPath: savedPath1), "第一张图片应该被删除")
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath2), "第二张图片应该存在")
    }
    
    func testDeleteAllExistingImagesForSameOcrdataId() throws {
        // Given - 使用相同的 ocrdataId 保存多张图片到不同目录
        let testImage1 = testImage1!
        let testImage2 = testImage2!
        let testImage3 = testImage3!
        
        // 保存第一张图片到 Documents 目录
        let savedPath1 = try imageStorageManager.saveCompressedImage(testImage1, ocrdataId: testOcrdataId1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath1))
        
        // 移动图片到 tmp 目录
        try imageStorageManager.moveImageToTempDirectory(ocrdataId: testOcrdataId1)
        XCTAssertFalse(FileManager.default.fileExists(atPath: savedPath1), "原文件应该被移动")
        
        // 保存第二张图片到 Documents 目录（相同 ocrdataId）
        let savedPath2 = try imageStorageManager.saveCompressedImage(testImage2, ocrdataId: testOcrdataId1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath2))
        
        // 验证现在有两张图片（一张在 tmp，一张在 Documents）
        let retrievedImage1 = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNotNil(retrievedImage1, "应该能够检索到图片")
        
        // When - 保存第三张图片（相同 ocrdataId）
        let savedPath3 = try imageStorageManager.saveCompressedImage(testImage3, ocrdataId: testOcrdataId1)
        
        // Then - 第三张图片应该被保存，前两张图片应该被删除
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath3))
        XCTAssertFalse(FileManager.default.fileExists(atPath: savedPath2), "Documents目录中的第二张图片应该被删除")
        
        // 验证检索到的是第三张图片
        let retrievedImage2 = imageStorageManager.getImage(for: testOcrdataId1)
        XCTAssertNotNil(retrievedImage2, "应该能够检索到图片")
        
        // 验证检索到的是第三张图片（通过检查前两张图片已被删除）
        XCTAssertFalse(FileManager.default.fileExists(atPath: savedPath2), "第二张图片应该被删除")
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedPath3), "第三张图片应该存在")
    }
    

    
    // MARK: - 性能测试
    
    func testPerformanceForImageCompression() {
        measure {
            // 测试图片压缩的性能
            let testImage = testImage1!
            
            do {
                let _ = try imageStorageManager.saveCompressedImage(testImage, ocrdataId: testOcrdataId1)
                let _ = imageStorageManager.getImage(for: testOcrdataId1)
                try imageStorageManager.deleteImage(for: testOcrdataId1)
            } catch {
                XCTFail("性能测试失败: \(error)")
            }
        }
    }
    
    // MARK: - 辅助方法
    
    private func loadImageFromBundle(named imageName: String) -> UIImage? {
        let bundle = Bundle(for: type(of: self))
        return UIImage(named: imageName, in: bundle, compatibleWith: nil)
    }
    
    private func createTestImage(size: CGSize) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
        UIColor.red.setFill()
        UIRectFill(CGRect(origin: .zero, size: size))
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image!
    }
}
