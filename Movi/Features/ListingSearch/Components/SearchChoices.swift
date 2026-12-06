import SwiftUI

// 선택값은 부모가 보관합니다. 조회만 다시 실행하므로 실패해도 입력이나 선택이 사라지지 않습니다.
struct SearchChoices<Content: View>: View {
    let operation: String
    let name: String
    @ViewBuilder let content: () -> Content

    private enum Phase { case loading, ready, failed }
    @State private var phase = Phase.loading
    @State private var attempt = 0

    var body: some View {
        Group {
            switch phase {
            case .loading:
                ProgressView().accessibilityLabel("\(name) 불러오는 중")
            case .ready:
                content()
            case .failed:
                VStack(spacing: AppSpacing.small) {
                    Text("\(name)을 불러오지 못했어요")
                    Button("다시 시도") { attempt += 1 }
                        .foregroundStyle(AppColors.actionText)
                        .frame(minHeight: AppControlSize.minimumTapTarget)
                }
            }
        }
        .task(id: attempt) {
            phase = .loading
            do {
                try await MockSearchResponse.shared.wait(for: operation)
                try Task.checkCancellation()
                phase = .ready
            } catch {
                if !Task.isCancelled { phase = .failed }
            }
        }
    }
}
