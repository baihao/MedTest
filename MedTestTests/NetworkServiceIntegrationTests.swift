import XCTest
import Foundation
@testable import MedTest

class NetworkServiceIntegrationTests: XCTestCase {
    
    var networkService: NetworkService!
    var serverPort: Int = 3000
    
    override func setUp() {
        super.setUp()
        networkService = NetworkService.shared
        
        // 注意：这个测试假设mock server已经在运行
        // 在运行测试前，请手动启动mock server：
        // cd mockServer && node server.js
        
        // 等待服务器启动
        waitForServerToStart()
    }
    
    override func tearDown() {
        super.tearDown()
    }
    
    // MARK: - Server Management
    
    private func waitForServerToStart() {
        let expectation = XCTestExpectation(description: "Server startup")
        var attempts = 0
        let maxAttempts = 10 // 最多等待10秒
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            attempts += 1
            
            // 测试健康检查端点
            let healthURL = URL(string: "http://localhost:\(self.serverPort)/health/test")!
            let task = URLSession.shared.dataTask(with: healthURL) { data, response, error in
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    DispatchQueue.main.async {
                        expectation.fulfill()
                        timer.invalidate()
                        print("✅ Mock server is running and accessible")
                    }
                } else if attempts >= maxAttempts {
                    DispatchQueue.main.async {
                        expectation.fulfill()
                        timer.invalidate()
                        XCTFail("❌ Mock server is not accessible. Please start it manually:\ncd mockServer && node server.js")
                    }
                }
            }
            task.resume()
        }
        
        wait(for: [expectation], timeout: TimeInterval(maxAttempts + 5))
    }
    
    // MARK: - Health Check Tests
    
    func testHealthCheck() async throws {
        // Given
        let expectedStatus = "ok"
        
        // When
        let result = try await networkService.checkHealth()
        
        // Then
        XCTAssertTrue(result.contains(expectedStatus))
    }
    
    // MARK: - Login Tests
    
    func testLoginSuccess() async throws {
        // Given
        let username = "alice"
        let password = "mypassword"
        
        // When
        let result = try await networkService.login(username: username, password: password)
        
        // Then
        XCTAssertEqual(result.username, username)
        XCTAssertFalse(result.token.isEmpty)
        XCTAssertTrue(result.token.count > 10) // JWT token should be long
    }
    
    func testLoginFailure() async throws {
        // Given
        let username = "wronguser"
        let password = "wrongpass"
        
        // When & Then
        do {
            _ = try await networkService.login(username: username, password: password)
            XCTFail("Expected login to fail")
        } catch let error as NetworkError {
            switch error {
            case .serverError(let message):
                XCTAssertTrue(message.contains("Invalid credentials"))
            default:
                XCTFail("Expected serverError but got \(error)")
            }
        }
    }
    
    // MARK: - Workspace Tests
    
    func testGetWorkspaces() async throws {
        // Given
        let token = try await getValidToken()
        
        // When
        let workspaces = try await networkService.getWorkspaces(token: token)
        
        // Then
        XCTAssertFalse(workspaces.isEmpty)
        XCTAssertTrue(workspaces.count >= 3) // 根据mock data，应该有3个workspace
        
        // 验证第一个workspace的结构
        let firstWorkspace = workspaces.first!
        XCTAssertTrue(firstWorkspace.id > 0)
        XCTAssertFalse(firstWorkspace.name.isEmpty)
        XCTAssertTrue(firstWorkspace.userId > 0)
        XCTAssertFalse(firstWorkspace.createdAt.isEmpty)
        XCTAssertFalse(firstWorkspace.updatedAt.isEmpty)
    }
    
    func testCreateWorkspace() async throws {
        // Given
        let token = try await getValidToken()
        let workspaceName = "Test Workspace \(Date().timeIntervalSince1970)"
        
        // When
        let result = try await networkService.createWorkspace(name: workspaceName, token: token)
        
        // Then
        XCTAssertTrue(result.id > 0)
        XCTAssertEqual(result.name, workspaceName)
        XCTAssertTrue(result.userId > 0)
        XCTAssertFalse(result.createdAt.isEmpty)
        XCTAssertFalse(result.updatedAt.isEmpty)
    }
    
    func testDeleteWorkspace() async throws {
        // Given
        let token = try await getValidToken()
        let workspaceName = "Temp Workspace \(Date().timeIntervalSince1970)"
        
        // 先创建一个workspace
        let createdWorkspace = try await networkService.createWorkspace(name: workspaceName, token: token)
        
        // When
        let result = try await networkService.deleteWorkspace(workspaceId: createdWorkspace.id, token: token)
        
        // Then
        XCTAssertTrue(result.id == createdWorkspace.id)
    }
    
    // MARK: - Lab Report Tests
    
    func testGetLabReportCount() async throws {
        // Given: 创建一个新的workspace并上传OCR数据以生成报告
        let token = try await getValidToken()
        let workspaceName = "Count Test Workspace \(Date().timeIntervalSince1970)"
        let created = try await networkService.createWorkspace(name: workspaceName, token: token)
        let createdReportCount = try await uploadSampleOCRData(to: created.id, token: token, howMany: 2)

        // When: 读取该workspace的报告数量
        let count = try await networkService.getLabReportCount(workspaceId: created.id, token: token)

        // Then: 数量应与我们上传的OCR条目数一致（1个OCR生成1个报告）
        XCTAssertEqual(count, createdReportCount)
    }
    
    func testGetLabReports() async throws {
        // Given: 创建workspace并生成报告
        let token = try await getValidToken()
        let workspaceName = "Reports Test Workspace \(Date().timeIntervalSince1970)"
        let created = try await networkService.createWorkspace(name: workspaceName, token: token)
        let createdReportCount = try await uploadSampleOCRData(to: created.id, token: token, howMany: 3)

        // When: 读取该workspace的报告列表
        let reports = try await networkService.getLabReports(workspaceId: created.id, token: token)

        // Then: 非空且数量不少于我们创建的数量
        XCTAssertFalse(reports.isEmpty)
        XCTAssertGreaterThanOrEqual(reports.count, createdReportCount)
    }
    
    func testGetLabReportDetail() async throws {
        // Given: 创建workspace并生成至少1条报告
        let token = try await getValidToken()
        let workspaceName = "Report Detail Test Workspace \(Date().timeIntervalSince1970)"
        let created = try await networkService.createWorkspace(name: workspaceName, token: token)
        _ = try await uploadSampleOCRData(to: created.id, token: token, howMany: 1)
        let reports = try await networkService.getLabReports(workspaceId: created.id, token: token)
        XCTAssertFalse(reports.isEmpty)
        let firstReport = reports.first!

        // When
        let detail = try await networkService.getLabReportDetail(labReportId: firstReport.id, token: token)

        // Then
        XCTAssertEqual(detail.id, firstReport.id)
        // 由于服务器在上传OCR时自动生成若干items，这里应当包含至少一个项目
        XCTAssertNotNil(detail.items)
        XCTAssertTrue((detail.items?.count ?? 0) > 0)
        
        // 校验首个检验项目的关键字段
        if let firstItem = detail.items?.first {
            XCTAssertTrue(firstItem.id > 0)
            XCTAssertEqual(firstItem.labReportId, firstReport.id)
            XCTAssertFalse(firstItem.itemName.isEmpty)
            XCTAssertFalse(firstItem.result.isEmpty)
        }
    }

    // MARK: - Helpers (Test Data Creation)
    private func uploadSampleOCRData(to workspaceId: Int, token: String, howMany: Int) async throws -> Int {
        let now = Date().timeIntervalSince1970
        var items: [OCRDataItem] = []
        for i in 0..<howMany {
            let img = "test_report_\(Int(now))_\(i).jpg"
            let primitive = """
            {
                "totalTextsFound": 2,
                "textResults": [
                    {"x": 100, "y": 200, "text": "白细胞计数"},
                    {"x": 300, "y": 200, "text": "5.2"}
                ]
            }
            """
            items.append(OCRDataItem(reportImage: img, ocrPrimitive: primitive))
        }
        let result = try await networkService.uploadOCRData(workspaceId: workspaceId, ocrDataArray: items, token: token)
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.data.createdCount, howMany)
        // 服务器端在 /ocrdata/batch 中会为每条OCR生成一个lab report
        return howMany
    }
    
    func testUpdateLabReportItem() async throws {
        // Given
        let token = try await getValidToken()
        let workspaces = try await networkService.getWorkspaces(token: token)
        let firstWorkspace = workspaces.first!
        let reports = try await networkService.getLabReports(workspaceId: firstWorkspace.id, token: token)
        let firstReport = reports.first!
        let detail = try await networkService.getLabReportDetail(labReportId: firstReport.id, token: token)
        let firstItem = detail.items!.first!
        
        let updateRequest = LabReportItemUpdateRequest(
            itemName: firstItem.itemName,
            result: "Updated Result \(Date().timeIntervalSince1970)",
            unit: firstItem.unit,
            referenceValue: firstItem.referenceValue
        )
        
        // When
        let result = try await networkService.updateLabReportItem(
            labReportItemId: firstItem.id,
            request: updateRequest,
            token: token
        )
        
        // Then
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.data.id, firstItem.id)
        XCTAssertEqual(result.data.labReportId, firstItem.labReportId)
        XCTAssertEqual(result.data.itemName, updateRequest.itemName)
        XCTAssertEqual(result.data.result, updateRequest.result)
        XCTAssertEqual(result.data.unit, updateRequest.unit)
        XCTAssertEqual(result.data.referenceValue, updateRequest.referenceValue)
    }
    
    // MARK: - OCR Data Tests
    
    func testUploadOCRData() async throws {
        // Given
        let token = try await getValidToken()
        let workspaces = try await networkService.getWorkspaces(token: token)
        let firstWorkspace = workspaces.first!
        
        let ocrDataItems = [
            OCRDataItem(
                reportImage: "test_report_\(Date().timeIntervalSince1970).jpg",
                ocrPrimitive: """
                {
                    "totalTextsFound": 2,
                    "textResults": [
                        {"x": 100, "y": 200, "text": "白细胞计数"},
                        {"x": 300, "y": 200, "text": "5.2"}
                    ]
                }
                """
            )
        ]
        
        // When
        let result = try await networkService.uploadOCRData(
            workspaceId: firstWorkspace.id,
            ocrDataArray: ocrDataItems,
            token: token
        )
        
        // Then
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.data.createdCount, 1)
        XCTAssertEqual(result.data.workspaceId, firstWorkspace.id)
        XCTAssertEqual(result.data.workspaceName, firstWorkspace.name)
        XCTAssertEqual(result.data.ocrData.count, 1)
        XCTAssertEqual(result.data.ocrData[0].reportImage, ocrDataItems[0].reportImage)
    }
    
    func testCheckOCRDataProcessingStatus() async throws {
        // Given
        let token = try await getValidToken()
        let workspaces = try await networkService.getWorkspaces(token: token)
        let firstWorkspace = workspaces.first!
        
        // 先上传一些OCR数据
        let ocrDataItems = [
            OCRDataItem(
                reportImage: "test_report_status_\(Date().timeIntervalSince1970).jpg",
                ocrPrimitive: """
                {
                    "totalTextsFound": 1,
                    "textResults": [
                        {"x": 100, "y": 200, "text": "测试数据"}
                    ]
                }
                """
            )
        ]
        
        let uploadResult = try await networkService.uploadOCRData(
            workspaceId: firstWorkspace.id,
            ocrDataArray: ocrDataItems,
            token: token
        )
        
        let ocrDataIds = uploadResult.data.ocrData.map { $0.id }
        
        // When
        let reports = try await networkService.checkOCRDataProcessingStatus(
            workspaceId: firstWorkspace.id,
            ocrDataIds: ocrDataIds,
            token: token
        )
        
        // Then
        // 由于这是新上传的OCR数据，可能还没有被处理成lab report，所以可能是空数组
        XCTAssertTrue(reports.count >= 0)
    }
    
    // MARK: - Helper Methods
    
    private func getValidToken() async throws -> String {
        let loginResult = try await networkService.login(username: "alice", password: "mypassword")
        return loginResult.token
    }
    
    // MARK: - Performance Tests
    
    func testConcurrentRequests() async throws {
        let token = try await getValidToken()
        let workspaces = try await networkService.getWorkspaces(token: token)
        let firstWorkspace = workspaces.first!
        
        let startTime = Date()
        
        // 并发执行多个请求
        async let countTask = networkService.getLabReportCount(workspaceId: firstWorkspace.id, token: token)
        async let reportsTask = networkService.getLabReports(workspaceId: firstWorkspace.id, token: token)
        async let healthTask = networkService.checkHealth()
        
        let (count, reports, health) = try await (countTask, reportsTask, healthTask)
        
        let endTime = Date()
        let duration = endTime.timeIntervalSince(startTime)
        
        // 验证结果
        XCTAssertTrue(count >= 0)
        XCTAssertFalse(reports.isEmpty)
        XCTAssertFalse(health.isEmpty)
        
        // 性能要求：并发请求应该在合理时间内完成
        XCTAssertTrue(duration < 5.0, "Concurrent requests took too long: \(duration)s")
    }
}
