import SwiftUI

// 검색 입력 중에는 키보드 공간을 확보합니다. 다른 탭으로 가면 하단 바는 다시 보입니다.
struct HideDockWhileTyping: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

struct MainTabsView: View {
    @State private var tab = MainTab.search
    @State private var typing = false

    var body: some View {
        VStack(spacing: 0) {
            // 검색 화면을 같은 자리에 유지해 탭을 다녀와도 검색 조건과 스크롤 위치를 보관합니다.
            ZStack {
                ListingSearchFlow()
                    .opacity(tab == .search ? 1 : 0)
                    .accessibilityHidden(tab != .search)
                    .allowsHitTesting(tab == .search)

                if tab != .search {
                    MockTabPage(tab: tab) { tab = .search }
                }
            }
            .onPreferenceChange(HideDockWhileTyping.self) { typing = $0 }

            if tab != .search || !typing {
                VehicleSearchDock(selection: $tab)
                    .padding(.horizontal, AppSpacing.large)
                    .padding(.bottom, AppSpacing.medium)
            }
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .background(AppColors.canvas.ignoresSafeArea())
    }
}

// 홈·비교·마이페이지는 탭 이동을 확인하는 화면입니다. 가격과 차량 정보는 검색과 같은 자료를 읽습니다.
private struct MockTabPage: View {
    let tab: MainTab
    let openSearch: () -> Void
    private let cars = Array(VehicleSearchCatalog.listings(for: .all).prefix(2))

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.medium) {
                Text(tab.rawValue)
                    .font(AppTypography.screenTitle)
                    .accessibilityAddTraits(.isHeader)
                switch tab {
                case .home:
                    Text("둘러볼 차량").font(AppTypography.sectionTitle)
                    ForEach(cars) { car in
                        HStack(spacing: AppSpacing.medium) {
                            ListingPhoto(listing: car)
                                .frame(width: 104, height: 72)
                                .clipped()
                                .clipShape(.rect(cornerRadius: 8))
                            VStack(alignment: .leading, spacing: 6) {
                                Text(car.name).font(AppTypography.itemTitle)
                                Text(car.price).font(AppTypography.label)
                            }
                            Spacer()
                        }.padding(12).background(AppColors.card, in: .rect(cornerRadius: 12))
                    }
                    Button("매물 검색하기", action: openSearch)
                        .foregroundStyle(AppColors.actionText)
                        .frame(minHeight: 44)
                case .compare:
                    Text("차량 비교").font(AppTypography.sectionTitle)
                    HStack(alignment: .top, spacing: AppSpacing.small) {
                        ForEach(cars) { car in
                            VStack(alignment: .leading, spacing: AppSpacing.small) {
                                ListingPhoto(listing: car)
                                    .frame(height: 88)
                                    .frame(maxWidth: .infinity)
                                    .clipped()
                                Text(car.name).font(AppTypography.itemTitle)
                                Text(car.price)
                                Text("\(String(car.year))년식")
                                Text(car.mileage)
                                Text(car.fuel)
                            }
                            .font(AppTypography.detail)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppColors.card, in: .rect(cornerRadius: 12))
                            .clipped()
                        }
                    }
                case .profile:
                    HStack(spacing: AppSpacing.small) {
                        AppIcon.profile.tinted(AppColors.textSecondary)
                        Text("게스트").font(AppTypography.itemTitle)
                        Spacer()
                    }.padding().background(AppColors.card, in: .rect(cornerRadius: 12))
                    LabeledContent("앱 이름", value: "movi")
                case .search:
                    EmptyView()
                }
            }
            .padding(AppSpacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(AppColors.textPrimary)
        .background(AppColors.canvas.ignoresSafeArea())
    }
}
