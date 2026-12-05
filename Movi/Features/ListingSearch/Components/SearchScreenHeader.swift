import SwiftUI

// 입력 화면과 결과 화면이 공유하는 상단 제목과 뒤로가기 버튼입니다.
struct SearchScreenHeader: View {
    let title: String
    // 기본값 false는 왼쪽 정렬입니다. 결과 화면은 true를 넘겨 제목을 가운데에 둡니다.
    var centered = false
    let onBack: () -> Void
    var onClose: (() -> Void)? = nil

    var body: some View {
        Text(title)
            .font(centered ? AppTypography.resultCount : AppTypography.sectionTitle)
            .foregroundStyle(AppColors.textPrimary)
            .accessibilityAddTraits(.isHeader)
            .padding(.leading, centered ? 0 : 64)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: centered ? .center : .leading)
            // 버튼을 제목 위의 왼쪽에 겹쳐 배치해 제목의 가운데 정렬이 밀리지 않게 합니다.
            .overlay(alignment: .leading) {
                Button(action: onBack) {
                    AppIcon.back.tinted(AppColors.textPrimary)
                        .frame(width: AppControlSize.minimumTapTarget, height: AppControlSize.minimumTapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("뒤로가기")
                .padding(.leading, AppSpacing.compact)
            }
            .overlay(alignment: .trailing) {
                if let onClose {
                    Button(action: onClose) {
                        AppIcon.close.tinted(AppColors.textPrimary)
                            .frame(width: AppControlSize.minimumTapTarget, height: AppControlSize.minimumTapTarget)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("닫기")
                    .padding(.trailing, AppSpacing.compact)
                }
            }
    }
}
