import SwiftUI

struct ListingFilterButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                AppIcon.filter.image.accessibilityHidden(true)
                
                Text("조건").font(AppTypography.label)
            }
            .foregroundStyle(AppColors.textPrimary)
            .padding(.horizontal, AppSpacing.compact)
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
