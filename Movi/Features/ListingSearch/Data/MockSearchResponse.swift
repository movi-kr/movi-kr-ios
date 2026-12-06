import Foundation

// Xcode 실행 인자로 특정 조회만 한 번 실패시켜, 데이터를 수정하지 않고 재시도를 확인합니다.
actor MockSearchResponse {
    static let shared = MockSearchResponse()
    private var pendingFailures: Set<String>

    init(arguments: [String] = ProcessInfo.processInfo.arguments) {
        #if DEBUG
        pendingFailures = Set(arguments.filter { $0.hasPrefix("-fail-") })
        #else
        pendingFailures = []
        #endif
    }

    func wait(for operation: String) async throws {
        try await Task.sleep(nanoseconds: 180_000_000)
        try Task.checkCancellation()
        if pendingFailures.remove("-fail-" + operation) != nil {
            throw URLError(.notConnectedToInternet)
        }
    }
}
