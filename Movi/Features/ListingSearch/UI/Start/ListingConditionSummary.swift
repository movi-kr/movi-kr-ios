import SwiftUI

// 선택 결과를 전달받아 요약하는 카드입니다. 실제 조건을 편집하는 화면과 분리합니다.
struct ListingConditionSummary: View {
    // 차종 범위와 구매 조건은 화면에서 전달받은 문자열입니다. 이 컴포넌트는 값을 바꾸지 않습니다.
    let vehicleScope: String
    let purchaseConditions: String

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.compact) {
            Text("선택한 조건")
                .font(AppTypography.itemTitle)
                .tracking(-0.16)
                .frame(minHeight: 24)
                .accessibilityAddTraits(.isHeader)

            summaryRow(title: "차종 범위", value: vehicleScope)
            summaryRow(title: "구매 조건", value: purchaseConditions)
        }
        .foregroundStyle(AppColors.textPrimary)
        .padding(AppSpacing.medium)
        .background(AppColors.card, in: .rect(cornerRadius: AppCornerRadius.compact))
    }

    // 왼쪽 라벨과 오른쪽 값을 가로로 배치합니다. Spacer가 중간의 남는 공간을 채웁니다.
    private func summaryRow(title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: AppSpacing.compact) {
            Text(title)
                .font(AppTypography.detail)
                .tracking(-0.13)
                .foregroundStyle(AppColors.textSecondary)
            Spacer(minLength: 0)
            Text(value)
                .font(AppTypography.label)
                .multilineTextAlignment(.trailing)
        }
        .frame(minHeight: 20)
        .accessibilityElement(children: .combine)
    }
}
