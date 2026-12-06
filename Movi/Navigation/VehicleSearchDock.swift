import SwiftUI

enum MainTab: String, CaseIterable {
    case home = "홈"
    case search = "검색"
    case compare = "비교"
    case profile = "마이페이지"

    var icon: AppIcon {
        switch self {
        case .home: .tabHome
        case .search: .tabSearch
        case .compare: .tabCompare
        case .profile: .tabProfile
        }
    }
}

// 하나의 선택 캡슐이 탭 사이를 이동합니다. 키보드나 VoiceOver로도 같은 버튼을 누를 수 있습니다.
struct VehicleSearchDock: View {
    @Binding var selection: MainTab
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var indicator

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases, id: \.self) { tab in
                let selected = tab == selection
                Button {
                    selection = tab
                } label: {
                    ZStack {
                        if selected {
                            Capsule()
                                .fill(AppColors.dockSelected)
                                .matchedGeometryEffect(id: "selected-tab", in: indicator)
                                .frame(maxWidth: 60, maxHeight: 42)
                        }
                        tab.icon.image
                            .scaleEffect(selected && !reduceMotion ? 1.08 : 1)
                    }
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.rawValue)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(5)
        .frame(height: 56)
        .background(AppColors.dockSmoke, in: Capsule())
        .background(.ultraThinMaterial, in: Capsule())
        .overlay { Capsule().strokeBorder(AppColors.dockRim) }
        .shadow(color: .black.opacity(0.18), radius: 16, y: 5)
        .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.76), value: selection)
    }
}
