import SwiftUI

// 시작 화면과 0건 결과에서 같은 초기화 버튼을 사용합니다.
struct ListingConditionResetButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("조건 초기화")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textPrimary)
                .padding(.horizontal, AppSpacing.compact)
                .frame(minHeight: 32)
                .background(AppColors.card, in: Capsule())
                .overlay { Capsule().strokeBorder(AppColors.borderSubtle) }
                .frame(minHeight: AppControlSize.minimumTapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
