import SwiftUI

// 같은 행과 상단 바를 세 단계에서 공유합니다. 단계에 따라 목록과 버튼 동작만 바뀝니다.
struct VehiclePickerView: View {
    enum Step: Hashable {
        case manufacturer
        case model(VehicleManufacturer)
        case year(VehicleModel)

        var operation: String {
            switch self {
            case .manufacturer: "manufacturer"
            case .model: "model"
            case .year: "year"
            }
        }

        var title: String {
            switch self {
            case .manufacturer: "제조사 선택"
            case .model: "모델 선택"
            case .year: "연식 선택"
            }
        }
    }

    let step: Step
    let onBack: () -> Void
    let onClose: () -> Void
    let onNext: (Step) -> Void
    let onSelect: (VehicleSelection) -> Void

    var body: some View {
        VStack(spacing: 0) {
            SearchScreenHeader(title: step.title, onBack: onBack, onClose: onClose)

            ScrollView {
                LazyVStack(alignment: .leading, spacing: AppSpacing.small) {
                    SearchChoices(operation: step.operation, name: "선택 목록") { choices }
                        .id(step)
                }
                .padding(.horizontal, AppSpacing.large)
                .padding(.vertical, AppSpacing.medium)
            }
            .ignoresSafeArea(.container, edges: .bottom)
        }
        .background(AppColors.canvas.ignoresSafeArea())
    }

    @ViewBuilder
    private var choices: some View {
        switch step {
        case .manufacturer:
            choice("전체") { onSelect(.all) }
            ForEach(VehicleManufacturer.allCases, id: \.self) { manufacturer in
                choice(manufacturer.rawValue) { onNext(.model(manufacturer)) }
            }
        case .model(let manufacturer):
            let models = VehicleSearchCatalog.models(for: manufacturer)
            HStack(spacing: AppSpacing.small) {
                Text(manufacturer.rawValue)
                    .font(AppTypography.sectionTitle)
                Text("\(models.count)개 모델")
                    .font(AppTypography.detail)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .padding(.vertical, AppSpacing.compact)
            .accessibilityAddTraits(.isHeader)

            choice("전체") { onSelect(.manufacturer(manufacturer)) }
            separator
            ForEach(models, id: \.self) { model in
                choice(model.name) { onNext(.year(model)) }
            }
        case .year(let model):
            VStack(alignment: .leading, spacing: AppSpacing.small) {
                Text(model.manufacturer.rawValue)
                    .font(AppTypography.detail)
                    .foregroundStyle(AppColors.textSecondary)
                Text(model.name)
                    .font(AppTypography.listingTitle)
            }
            .padding(.bottom, AppSpacing.small)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            choice("전체") { onSelect(.model(model, year: nil)) }
            if model.years.isEmpty {
                Text("선택할 수 있는 연식 정보가 없어요. 전체 연식으로 검색할 수 있어요.")
                    .font(AppTypography.detail)
                    .foregroundStyle(AppColors.textSecondary)
                    .padding(.top, AppSpacing.small)
            } else {
                separator
                ForEach(model.years, id: \.self) { year in
                    choice("\(year)년") { onSelect(.model(model, year: year)) }
                }
            }
        }
    }

    private var separator: some View {
        Rectangle().fill(AppColors.borderSubtle).frame(height: 1).accessibilityHidden(true)
    }

    private func choice(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(AppTypography.itemTitle)
                Spacer(minLength: AppSpacing.compact)
                AppIcon.next.tinted(AppColors.textPrimary)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(AppColors.textPrimary)
            .padding(.horizontal, AppSpacing.medium)
            .padding(.vertical, AppSpacing.small)
            .frame(minHeight: AppControlSize.primaryHeight)
            .background(AppColors.card, in: .rect(cornerRadius: AppCornerRadius.compact))
        }
        .buttonStyle(.plain)
    }
}
