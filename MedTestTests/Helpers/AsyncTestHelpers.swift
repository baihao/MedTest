import Foundation
import XCTest
import Combine
@testable import MedTest

extension XCTestCase {
    
    // MARK: - 等待异步操作完成
    func waitForAsyncOperation<T>(_ operation: @escaping () async -> T, timeout: TimeInterval = 1.0) async -> T {
        let expectation = XCTestExpectation(description: "Async operation completion")
        var result: T!
        
        Task {
            result = await operation()
            expectation.fulfill()
        }
        
        await fulfillment(of: [expectation], timeout: timeout)
        return result
    }
    
    // MARK: - 等待 @Published 属性变化
    func waitForPublishedValue<T: Equatable>(
        _ publisher: AnyPublisher<T, Never>,
        expectedValue: T,
        timeout: TimeInterval = 1.0
    ) async {
        let expectation = XCTestExpectation(description: "Published value change")
        
        var cancellable: AnyCancellable?
        cancellable = publisher
            .dropFirst() // 跳过初始值
            .sink { value in
                if value == expectedValue {
                    expectation.fulfill()
                    cancellable?.cancel()
                }
            }
        
        await fulfillment(of: [expectation], timeout: timeout)
    }
    
    // MARK: - 等待 @Published 属性变为特定状态
    func waitForPublishedState<T>(
        _ publisher: AnyPublisher<T, Never>,
        predicate: @escaping (T) -> Bool,
        timeout: TimeInterval = 1.0
    ) async {
        let expectation = XCTestExpectation(description: "Published state change")
        
        var cancellable: AnyCancellable?
        cancellable = publisher
            .dropFirst() // 跳过初始值
            .sink { value in
                if predicate(value) {
                    expectation.fulfill()
                    cancellable?.cancel()
                }
            }
        
        await fulfillment(of: [expectation], timeout: timeout)
    }
    
    // MARK: - 验证 @Published 属性在指定时间内不变化
    func assertPublishedValueDoesNotChange<T: Equatable>(
        _ publisher: AnyPublisher<T, Never>,
        expectedValue: T,
        timeout: TimeInterval = 0.5
    ) async {
        let expectation = XCTestExpectation(description: "Value should not change")
        expectation.isInverted = true // 反转期望，如果触发则失败
        
        var cancellable: AnyCancellable?
        cancellable = publisher
            .dropFirst() // 跳过初始值
            .sink { value in
                if value != expectedValue {
                    expectation.fulfill()
                    cancellable?.cancel()
                }
            }
        
        await fulfillment(of: [expectation], timeout: timeout)
    }
}
