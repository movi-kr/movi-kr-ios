import SwiftUI

// 이 뷰는 후보를 표시합니다. 어떤 모델로 검색할지는 부모에게 onSelect로 알려줍니다.
struct ModelCandidateList: View {
    let models: [VehicleModel]
    let onSelect: (VehicleModel) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("차량 모델")
                .font(AppTypography.detail)
                .foregroundStyle(AppColors.textSecondary)
                .frame(minHeight: 28, alignment: .topLeading)
                .accessibilityAddTraits(.isHeader)

            if models.isEmpty {
                Text("일치하는 모델이 없어요")
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textSecondary)
            }
            ForEach(models, id: \.fullName) { model in
                Button {
                    onSelect(model)
                } label: {
                    VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
                        Text(model.fullName)
                            .font(AppTypography.label)
                            .foregroundStyle(AppColors.textPrimary)
                        Text(model.yearSummary)
                            .font(AppTypography.modelYear)
                            .foregroundStyle(AppColors.textMuted)
                    }
                    .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, AppSpacing.extraSmall)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
