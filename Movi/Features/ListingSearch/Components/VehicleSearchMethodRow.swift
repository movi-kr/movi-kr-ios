import SwiftUI

// 두 검색 방법이 동일한 배치를 사용하고, 아이콘과 두 줄의 문구만 바뀝니다.
struct VehicleSearchMethodRow: View {
    // 호출하는 화면에서 아이콘과 두 문구를 넘깁니다. 이 행은 배치만 담당합니다.
    let icon: AppIcon
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: AppSpacing.compact) {
            icon.tinted(AppColors.textPrimary)
                .frame(width: AppControlSize.minimumTapTarget, height: AppControlSize.minimumTapTarget)
                .background(AppColors.surfaceSubtle, in: .rect(cornerRadius: AppCornerRadius.compact))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
                Text(title)
                    .font(AppTypography.sectionTitle)
                    .tracking(-0.17)
                    .foregroundStyle(AppColors.textPrimary)
                    .frame(minHeight: 24)

                Text(subtitle)
                    .font(AppTypography.detail)
                    .tracking(-0.13)
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(minHeight: 20)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            AppIcon.next.tinted(AppColors.textPrimary)
                .accessibilityHidden(true)
        }
        .padding(.trailing, 30)
        .padding(.vertical, AppSpacing.medium)
        .frame(minHeight: 88)
        // VoiceOver가 제목과 보조 문구를 한 행으로 읽도록 묶습니다.
        .accessibilityElement(children: .combine)
    }
}
