import SwiftUI

// 검색 화면 하단에 고정되는 공통 막대입니다. 현재 검색 선택 표시와 각 탭 아이콘을 그립니다.
struct VehicleSearchDock: View {
    var body: some View {
        // 현재 구현된 검색 진입 화면의 선택 상태를 보여줍니다.
        HStack(spacing: 0) {
            item(.tabHome, label: "홈")
            item(.tabSearch, label: "검색", isSelected: true)
            item(.tabCompare, label: "비교")
            item(.tabProfile, label: "마이페이지")
        }
        // 5pt는 막대 테두리와 탭 사이 내부 여백입니다. 화면 끝과의 간격은 막대를 배치하는 화면이 정합니다.
        .padding(5)
        .frame(height: 56)
        .background {
            Capsule()
                .fill(AppColors.dockSmoke)
                .background(.ultraThinMaterial, in: Capsule())
        }
        .overlay {
            Capsule().strokeBorder(AppColors.dockRim, lineWidth: 1)
        }
        .shadow(color: Color(red: 15 / 255, green: 18 / 255, blue: 38 / 255).opacity(0.18), radius: 16, y: 5)
    }

    // 각 탭은 같은 크기의 칸을 공유합니다. 선택된 탭만 배경과 VoiceOver 선택 상태를 적용합니다.
    private func item(_ icon: AppIcon, label: String, isSelected: Bool = false) -> some View {
        icon.image
            .frame(width: 60, height: 42)
            .background(isSelected ? AppColors.dockSelected : .clear, in: Capsule())
            .frame(maxWidth: .infinity, minHeight: 46)
            .accessibilityLabel(label)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
