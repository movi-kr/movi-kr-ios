import SwiftUI

// 전체 매물이나 검색어로 찾은 매물을 보여주는 화면입니다.
struct ListingSearchView: View {
    let request: VehicleSearchRequest
    // 검색어 입력 화면이 조회를 마쳤다면 그 결과를 그대로 받습니다. 최초 조회가 필요한 경우 nil을 받습니다.
    let initialListings: [VehicleListing]?
    let loadListings: VehicleSearchLoader
    // 이동과 조건 초기화는 부모가 정한 함수로 요청합니다. 결과 화면은 언제 호출할지만 정합니다.
    let onBack: () -> Void
    let onReset: () -> Void

    // 조회 중, 응답 성공, 실패를 구분합니다. 성공 상태만 실제 매물 배열을 들고 있습니다.
    private enum State {
        case loading
        case loaded([VehicleListing])
        case failed
    }

    @State private var state: State = .loading
    // 재시도 횟수를 task의 id로 사용합니다. 버튼으로 값을 올리면 같은 조건의 조회 작업이 다시 실행됩니다.
    @State private var attempt = 0
    @State private var showsFailureToast = false

    // 전달받은 결과가 있으면 우선 사용합니다. ?? 오른쪽 값은 왼쪽이 nil일 때만 사용합니다.
    private var resultState: State {
        initialListings.map(State.loaded) ?? state
    }

    // 확정된 결과가 있을 때만 대수를 붙입니다. 조회하는 동안은 0대라고 표시하지 않습니다.
    private var title: String {
        if case .loaded(let listings) = resultState { return "매물 \(listings.count)대" }
        return "매물 리스트"
    }

    var body: some View {
        VStack(spacing: 0) {
            SearchScreenHeader(title: title, centered: true, onBack: onBack)
            appliedConditions
            Rectangle().fill(AppColors.borderSubtle).frame(height: 1)

            switch resultState {
            // 조회 중에는 카드 자리 두 곳을 스켈레톤으로 보여줍니다.
            case .loading:
                ScrollView {
                    VStack(spacing: AppSpacing.compact) {
                        skeleton
                        skeleton
                    }
                    .padding(AppSpacing.medium)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("매물을 불러오는 중")
                }
            case .loaded(let listings) where listings.isEmpty:
                emptyResults
            case .loaded(let listings):
                ScrollView {
                    // LazyVStack은 긴 목록에서 화면에 필요한 뷰부터 만듭니다. ForEach는 매물 id로 카드들을 구분합니다.
                    LazyVStack(spacing: AppSpacing.compact) {
                        ForEach(listings) { listing in
                            ListingResultCard(listing: listing)
                        }
                    }
                    .padding(.horizontal, AppSpacing.medium)
                    .padding(.vertical, AppSpacing.compact)
                }
            case .failed:
                VStack(spacing: AppSpacing.medium) {
                    Text("매물을 불러오지 못했어요")
                        .font(AppTypography.sectionTitle)
                    Button("다시 시도") { attempt += 1 }
                        .font(AppTypography.label)
                        .foregroundStyle(AppColors.actionText)
                        .frame(minHeight: AppControlSize.minimumTapTarget)
                }
                .foregroundStyle(AppColors.textPrimary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: AppSpacing.compact) {
                // 실패 직후 하단에 일시 안내를 띄웁니다. 안내가 사라져도 본문에서 재시도할 수 있습니다.
                if showsFailureToast {
                    Text("매물을 불러오지 못했어요")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.card)
                        .padding(.horizontal, AppSpacing.compact)
                        .frame(minHeight: 40)
                        .background(AppColors.textPrimary, in: Capsule())
                }

                VehicleSearchDock()
            }
            .padding(.horizontal, AppSpacing.large)
            .padding(.bottom, AppSpacing.medium)
        }
        // 하단 막대의 16pt 여백을 기기 프레임 끝 기준으로 계산하도록 합니다.
        .ignoresSafeArea(.container, edges: .bottom)
        .background(AppColors.canvas.ignoresSafeArea())
        .task(id: attempt) {
            guard initialListings == nil else { return }
            await load()
        }
    }

    // 검색어를 표시하는 칩은 눌러서 편집할 수 있고, 전체 조회는 현재 조건을 읽기만 합니다.
    private var appliedConditions: some View {
        ScrollView(.horizontal) {
            HStack(spacing: AppSpacing.small) {
                if case .keyword = request {
                    Button(action: onBack) { conditionChip }
                        .buttonStyle(.plain)
                        .accessibilityHint("검색어 입력 화면으로 돌아갑니다")
                } else {
                    conditionChip
                }
            }
            .padding(.horizontal, AppSpacing.medium)
            .frame(minHeight: 44)
        }
        .scrollIndicators(.hidden)
    }

    private var conditionChip: some View {
        Text(request.label)
            .font(AppTypography.label)
            .foregroundStyle(AppColors.textPrimary)
            .padding(.horizontal, 13)
            .frame(minHeight: 36)
            .background(AppColors.card, in: Capsule())
            .overlay { Capsule().strokeBorder(AppColors.borderSubtle) }
            .frame(minHeight: AppControlSize.minimumTapTarget)
            .contentShape(Rectangle())
    }

    private var skeleton: some View {
        RoundedRectangle(cornerRadius: AppCornerRadius.listingCard)
            .fill(AppColors.skeleton)
            .frame(height: 254)
    }

    // 조회에 성공했지만 매물이 없을 때 표시합니다. 조건 초기화는 부모가 전체 목록으로 연결합니다.
    private var emptyResults: some View {
        ScrollView {
            VStack(spacing: AppSpacing.medium) {
                AppBrand.emptyResultMark
                    .resizable()
                    .scaledToFit()
                    .frame(width: 128, height: 128)
                    .accessibilityHidden(true)
                Text("조건에 맞는 매물이 없어요")
                    .font(AppTypography.itemTitle)
                    .foregroundStyle(AppColors.textPrimary)
                Button(action: onReset) {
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
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .containerRelativeFrame(.vertical)
        }
    }

    // 조회 시작 때 상태를 초기화합니다. 결과를 받은 뒤 취소 여부를 확인하고 화면을 갱신합니다.
    private func load() async {
        state = .loading
        showsFailureToast = false
        do {
            let outcome = try await loadListings(request)
            try Task.checkCancellation()
            switch outcome {
            case .listings(let listings): state = .loaded(listings)
            case .noMatchingModel: state = .loaded([])
            }
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed
            showsFailureToast = true
            // 3초가 지나면 실패 토스트만 숨깁니다. 새 조회가 시작됐거나 화면을 떠났다면 이전 작업이 상태를 덮지 않습니다.
            try? await Task.sleep(for: .seconds(3))
            if !Task.isCancelled { showsFailureToast = false }
        }
    }
}
