import XCTest
import UIKit
import Vision

@testable import MedTest

class TextRecognizerHelperTests: XCTestCase {
    
    var textRecognizerHelper: TextRecognizerHelper!
    var testImage1: UIImage!
    var testImage2: UIImage!
    var testImage3: UIImage!
    
    override func setUp() {
        super.setUp()
        textRecognizerHelper = TextRecognizerHelper.shared
        loadTestImages()
    }
    
    override func tearDown() {
        textRecognizerHelper = nil
        testImage1 = nil
        testImage2 = nil
        testImage3 = nil
        super.tearDown()
    }
    
    // MARK: - 辅助方法
    
    private func loadImageFromBundle(named imageName: String) -> UIImage? {
        let bundle = Bundle(for: type(of: self))
        return UIImage(named: imageName, in: bundle, compatibleWith: nil)
    }
    
    private func loadTestImages() {
        testImage1 = loadImageFromBundle(named: "test1.jpg")
        testImage2 = loadImageFromBundle(named: "test2.jpg")
        testImage3 = loadImageFromBundle(named: "test3.PNG")
        
        XCTAssertNotNil(testImage1, "test1.jpg 应该能正确加载")
        XCTAssertNotNil(testImage2, "test2.jpg 应该能正确加载")
        XCTAssertNotNil(testImage3, "test3.PNG 应该能正确加载")
    }
    
    // MARK: - 核心测试用例
    
    func testTextPositionInTestImage1() async throws {
        guard let image = testImage1 else {
            XCTFail("testImage1 未加载")
            return
        }
        
        let result = try await textRecognizerHelper.recognizeText(in: image)
        XCTAssertGreaterThan(result.totalTextsFound, 0, "test1.jpg 应该识别到文字")
        
        var hospitalTextPosition: (x: Int, y: Int)?
        var wbcTextPosition: (x: Int, y: Int)?
        
        // 查找目标文字
        for primitive in result.textResults {
            if primitive.text.contains("北京大学人民医院") {
                hospitalTextPosition = (primitive.x, primitive.y)
            }
            if primitive.text.contains("白细胞计数") {
                wbcTextPosition = (primitive.x, primitive.y)
            }
        }
        
        XCTAssertNotNil(hospitalTextPosition, "应该识别到 '北京大学人民医院'")
        XCTAssertNotNil(wbcTextPosition, "应该识别到 '白细胞计数'")
        
        // 验证相对位置：医院名称应该在白细胞计数的上面
        if let hospitalPos = hospitalTextPosition, let wbcPos = wbcTextPosition {
            // 在左上角原点坐标系中，Y值越小越靠上
            XCTAssertLessThan(hospitalPos.y, wbcPos.y, "'北京大学人民医院' 应该在 '白细胞计数' 的上面")
            
            print("test1.jpg 文字位置验证:")
            print("  - '北京大学人民医院' 位置: (\(hospitalPos.x), \(hospitalPos.y))")
            print("  - '白细胞计数' 位置: (\(wbcPos.x), \(wbcPos.y))")
            print("  - 相对位置: \(hospitalPos.y < wbcPos.y ? "正确" : "错误")")
        }
    }
    
    func testTextPositionInTestImage2() async throws {
        guard let image = testImage2 else {
            XCTFail("testImage2 未加载")
            return
        }
        
        let result = try await textRecognizerHelper.recognizeText(in: image)
        XCTAssertGreaterThan(result.totalTextsFound, 0, "test2.jpg 应该识别到文字")
        
        var hospitalTextPosition: (x: Int, y: Int)?
        var wbcTextPosition: (x: Int, y: Int)?
        
        // 查找目标文字
        for primitive in result.textResults {
            if primitive.text.contains("北京大学人民医院") {
                hospitalTextPosition = (primitive.x, primitive.y)
            }
            if primitive.text.contains("白细胞计数") {
                wbcTextPosition = (primitive.x, primitive.y)
            }
        }
        
        XCTAssertNotNil(hospitalTextPosition, "应该识别到 '北京大学人民医院'")
        XCTAssertNotNil(wbcTextPosition, "应该识别到 '白细胞计数'")
        
        // 验证相对位置：医院名称应该在白细胞计数的上面
        if let hospitalPos = hospitalTextPosition, let wbcPos = wbcTextPosition {
            XCTAssertLessThan(hospitalPos.y, wbcPos.y, "'北京大学人民医院' 应该在 '白细胞计数' 的上面")
            
            print("test2.jpg 文字位置验证:")
            print("  - '北京大学人民医院' 位置: (\(hospitalPos.x), \(hospitalPos.y))")
            print("  - '白细胞计数' 位置: (\(wbcPos.x), \(wbcPos.y))")
            print("  - 相对位置: \(hospitalPos.y < wbcPos.y ? "正确" : "错误")")
        }
    }
    
    func testTextPositionInTestImage3() async throws {
        guard let image = testImage3 else {
            XCTFail("test3.PNG 未加载")
            return
        }
        
        let result = try await textRecognizerHelper.recognizeText(in: image)
        XCTAssertGreaterThan(result.totalTextsFound, 0, "test3.PNG 应该识别到文字")
        
        print("OCR 识别结果统计:")
        print("  - 总文字数量: \(result.totalTextsFound)")
        print("  - 识别到的文字:")
        for (index, primitive) in result.textResults.enumerated() {
            print("    \(index + 1). '\(primitive.text)' @ (\(primitive.x), \(primitive.y))")
        }
        
        var hospitalTextPosition: (x: Int, y: Int)?
        var wbcTextPosition: (x: Int, y: Int)?
        
        // 查找目标文字（注意这里是"北京清华长庚医院"）
        for primitive in result.textResults {
            if primitive.text.contains("北京清华长庚医院") {
                hospitalTextPosition = (primitive.x, primitive.y)
            }
            if primitive.text.contains("红细胞计数") {
                wbcTextPosition = (primitive.x, primitive.y)
            }
        }
        
        XCTAssertNotNil(hospitalTextPosition, "应该识别到 '北京清华长庚医院'")
        XCTAssertNotNil(wbcTextPosition, "应该识别到 '白细胞计数'")
        
        // 验证相对位置：医院名称应该在白细胞计数的上面
        if let hospitalPos = hospitalTextPosition, let wbcPos = wbcTextPosition {
            XCTAssertLessThan(hospitalPos.y, wbcPos.y, "'北京清华长庚医院' 应该在 '白细胞计数' 的上面")
            
            print("test3.PNG 文字位置验证:")
            print("  - '北京清华长庚医院' 位置: (\(hospitalPos.x), \(hospitalPos.y))")
            print("  - '白细胞计数' 位置: (\(wbcPos.x), \(wbcPos.y))")
            print("  - 相对位置: \(hospitalPos.y < wbcPos.y ? "正确" : "错误")")
        }
    }
    
    // MARK: - 辅助测试用例
    
    func testOCRRecognitionQuality() async throws {
        // 测试 OCR 识别质量
        guard let image = testImage1 else {
            XCTFail("testImage1 未加载")
            return
        }
        
        let result = try await textRecognizerHelper.recognizeText(in: image)
        
        // 验证识别结果的基本结构
        XCTAssertGreaterThan(result.totalTextsFound, 0, "应该识别到文字")
        XCTAssertEqual(result.totalTextsFound, result.textResults.count, "totalTextsFound 应该等于 textResults 的数量")
        
        // 打印识别结果用于调试
        print("OCR 识别结果统计:")
        print("  - 总文字数量: \(result.totalTextsFound)")
        print("  - 识别到的文字:")
        for (index, primitive) in result.textResults.enumerated() {
            print("    \(index + 1). '\(primitive.text)' @ (\(primitive.x), \(primitive.y))")
        }
    }
    
    func testTextRecognitionWithDifferentImageFormats() async throws {
        // 测试不同格式图片的识别效果
        
        // 测试 JPG 格式
        if let jpgImage = testImage1 {
            let jpgResult = try await textRecognizerHelper.recognizeText(in: jpgImage)
            XCTAssertGreaterThan(jpgResult.totalTextsFound, 0, "JPG 图片应该能识别到文字")
        }
        
        // 测试 PNG 格式
        if let pngImage = testImage3 {
            let pngResult = try await textRecognizerHelper.recognizeText(in: pngImage)
            XCTAssertGreaterThan(pngResult.totalTextsFound, 0, "PNG 图片应该能识别到文字")
        }
    }
}
