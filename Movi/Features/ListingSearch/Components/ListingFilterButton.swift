import SwiftUI

// 매물 목록의 조건 편집에 쓸 버튼입니다. 눌렀을 때 실행할 함수는 이 뷰를 사용하는 화면에서 전달합니다.
struct ListingFilterButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                AppIcon.filter.tinted(AppColors.textPrimary).accessibilityHidden(true)
                
                Text("조건").font(AppTypography.label)
            }
            .foregroundStyle(AppColors.textPrimary)
            .padding(.horizontal, AppSpacing.compact)
            // 겉으로 보이는 캡슐은 최소 36pt입니다. 테두리 밖의 frame과 contentShape가 실제 터치 영역을 44pt로 넓힙니다.
            .frame(minHeight: 36)
            .overlay {
                Capsule().strokeBorder(AppColors.textPrimary, lineWidth: 1.25)
            }
            .frame(minHeight: AppControlSize.minimumTapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
