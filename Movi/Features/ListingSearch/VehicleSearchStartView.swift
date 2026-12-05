import SwiftUI

// 검색창, 검색 방법, 선택 조건 요약을 보여주는 첫 화면입니다.
struct VehicleSearchStartView: View {
    // let은 이 뷰가 전달받아 쓰는 고정 입력값입니다. 대수는 부모 화면이 전달합니다.
    let resultCount: Int
    let vehicleSelection: VehicleSelection
    // () -> Void는 인자와 반환값이 없는 함수 타입입니다. 버튼을 눌렀을 때 실행할 코드를 부모가 넘겨줍니다.
    let onSearchKeyword: () -> Void
    let purchase: PurchaseConditions
    let onConditions: () -> Void
    let onSelectModel: () -> Void
    let onReset: () -> Void
    let onShowResults: () -> Void

    var body: some View {
        // ScrollView 안에 세로 묶음인 VStack을 넣어 작은 화면에서도 콘텐츠를 스크롤할 수 있게 합니다.
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                searchMethods
                ListingConditionSummary(vehicleScope: vehicleSelection.label, purchaseConditions: purchase.label)
            }
            .padding(.horizontal, AppSpacing.large)
        }
        // safeAreaInset은 고정 버튼이 차지하는 높이만큼 스크롤 영역의 끝을 확보합니다.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // 목록을 스크롤해도 검색 버튼과 하단 도구 막대는 제자리에 둡니다.
            VStack(spacing: AppSpacing.compact) {
                if vehicleSelection != .all || purchase != PurchaseConditions() {
                    ListingConditionResetButton(action: onReset)
                }
                Button(action: onShowResults) {
                    Text("\(resultCount)대 매물 검색")
                        .font(AppTypography.itemTitle)
                        .tracking(-0.16)
                        .foregroundStyle(AppColors.actionOnPrimary)
                        // 안쪽 여백과 버튼 크기를 먼저 정하고 배경을 칠합니다. modifier를 붙이는 순서가 결과에 영향을 줍니다.
                        .padding(.vertical, AppSpacing.small)
                        .frame(maxWidth: .infinity, minHeight: AppControlSize.primaryHeight)
                        .background(AppColors.actionPrimary, in: .rect(cornerRadius: AppCornerRadius.compact))
                }
                .buttonStyle(.plain)
                // 접근성 식별자로 UI 테스트에서 버튼 문구에 의존하지 않고 이 요소를 찾을 수 있습니다.
                .accessibilityIdentifier("vehicle-search-show-results")

                VehicleSearchDock()
            }
            .padding(.horizontal, AppSpacing.large)
            .padding(.bottom, AppSpacing.medium)
        }
        // Figma의 16pt는 기기 하단 기준입니다. 안전 영역 여백이 중복되지 않게 합니다.
        .ignoresSafeArea(.container, edges: .bottom)
        .background(AppColors.canvas.ignoresSafeArea())
    }

    // 계산 프로퍼티입니다. 값을 따로 저장하지 않고 읽을 때 제목과 검색창 뷰를 구성합니다.
    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("어떤 차를 찾으세요?")
                .font(AppTypography.screenTitle)
                .tracking(-0.24)
                .foregroundStyle(AppColors.textPrimary)
                .frame(minHeight: 32, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            // 검색창처럼 보이는 버튼입니다. 실제 텍스트 입력은 이 버튼으로 이동한 다음 화면에서 받습니다.
            Button(action: onSearchKeyword) {
                HStack(spacing: AppSpacing.small) {
                    AppIcon.search.tinted(AppColors.textPrimary).accessibilityHidden(true)
                    Text("제조사나 모델명을 검색해 보세요")
                        .font(AppTypography.body)
                        .tracking(-0.15)
                        .foregroundStyle(AppColors.textSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, AppSpacing.small)
                .frame(maxWidth: .infinity, minHeight: AppControlSize.primaryHeight, alignment: .leading)
                .background(AppColors.card, in: .rect(cornerRadius: AppCornerRadius.searchField))
                .overlay {
                    RoundedRectangle(cornerRadius: AppCornerRadius.searchField)
                        .strokeBorder(AppColors.borderSubtle, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("vehicle-search-open-keyword")
        }
        .padding(.top, AppSpacing.large)
        .padding(.bottom, 2)
    }

    // 차종 행을 누르면 제조사 선택부터 시작합니다. 구매 조건 행은 같은 배치를 사용합니다.
    private var searchMethods: some View {
        VStack(spacing: 0) {
            Button(action: onSelectModel) {
                VehicleSearchMethodRow(
                    icon: .car,
                    title: "모델로 찾기",
                    subtitle: "제조사 · 모델 · 연식"
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("vehicle-search-open-model-picker")

            Rectangle()
                .fill(AppColors.borderSubtle)
                .frame(height: 1)
                .accessibilityHidden(true)

            Button(action: onConditions) {
                VehicleSearchMethodRow(icon: .filter, title: "조건으로 찾기", subtitle: "연료 · 주행거리 · 옵션 · 예산")
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
