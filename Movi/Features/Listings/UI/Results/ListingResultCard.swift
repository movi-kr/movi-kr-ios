import SwiftUI

// 차량 사진, 매물 정보, 가격을 표시하는 카드 한 장입니다. 같은 뷰에 다른 매물을 전달해 재사용합니다.
struct ListingResultCard: View {
    let listing: VehicleListing
    let onDetail: () -> Void

    // 카드마다 펼침 상태를 따로 가집니다. 한 카드의 버튼을 눌러도 다른 카드 상태는 바뀌지 않습니다.
    @State private var isExpanded = false

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading) {
                HStack(alignment: .top, spacing: AppSpacing.small) {
                    VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
                        Text(listing.name).font(AppTypography.listingTitle)
                        // 연식은 천 단위로 묶지 않도록 Swift 문자열로 변환한 뒤 표시합니다.
                        Text("\(String(listing.year))년식 · \(listing.mileage)").font(AppTypography.detail)
                    }
                    Spacer(minLength: 0)
                    Button {
                        isExpanded.toggle()
                    } label: {
                        HStack(spacing: AppSpacing.extraSmall) {
                            Text(isExpanded ? "접기" : "간단히 보기")
                                .font(AppTypography.label)
                            AppIcon.down.tinted(AppColors.mediaOnPhoto)
                                .rotationEffect(.degrees(isExpanded ? 180 : 0))
                                .accessibilityHidden(true)
                        }
                        .padding(.horizontal, AppSpacing.compact)
                        .frame(minHeight: AppControlSize.minimumTapTarget)
                        .background(AppColors.materialPhotoControl, in: Capsule())
                        .overlay { Capsule().strokeBorder(AppColors.mediaOnPhoto.opacity(0.6)) }
                    }
                    .buttonStyle(.plain)
                }

                // Spacer가 제목과 가격 사이를 채워 차량 사진이 가운데 보이게 합니다.
                Spacer(minLength: 56)

                HStack(alignment: .bottom) {
                    Text(listing.price).font(AppTypography.price)
                    Spacer(minLength: 0)
                    Text(listing.status.rawValue)
                        .font(AppTypography.caption)
                        .padding(.horizontal, AppSpacing.small)
                        .padding(.vertical, AppSpacing.extraSmall)
                        .background(AppColors.materialPhotoControl, in: Capsule())
                }
            }
            .foregroundStyle(AppColors.mediaOnPhoto)
            .padding(AppSpacing.medium)
            .frame(minHeight: 254)
            .background {
                // 카드가 실제로 받은 크기로 사진을 채운 뒤, 넘친 부분을 잘라 카드 밖에 보이지 않게 합니다.
                GeometryReader { geometry in
                    ListingPhoto(listing: listing)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                }
                .accessibilityHidden(true)
                .overlay {
                    // 사진의 위아래에 음영을 더해 흰 글자가 읽히게 합니다. stops의 위치는 위쪽 0부터 아래쪽 1까지입니다.
                    let shade = Color(red: 8 / 255, green: 12 / 255, blue: 20 / 255)
                    LinearGradient(
                        stops: [
                            .init(color: shade.opacity(0.77), location: 0),
                            .init(color: shade.opacity(0.39), location: 0.25),
                            .init(color: shade.opacity(0.04), location: 0.43),
                            .init(color: shade.opacity(0.02), location: 0.58),
                            .init(color: shade.opacity(0.52), location: 0.8),
                            .init(color: shade.opacity(0.9), location: 1),
                        ], startPoint: .top, endPoint: .bottom)
                }
            }

            // 상태가 true일 때만 상세 정보 블록을 카드 아래에 추가합니다.
            if isExpanded {
                VStack(alignment: .leading, spacing: AppSpacing.compact) {
                    Text("차량 정보").font(AppTypography.sectionTitle)
                    detail("주행거리", value: listing.mileage)
                    detail("트림 · 연료", value: "\(listing.trim) · \(listing.fuel)")
                    detail("주요 옵션", value: listing.optionNames)
                    Button(action: onDetail) {
                        HStack(spacing: AppSpacing.extraSmall) {
                            Text("차량 상세 보기")
                                .font(AppTypography.label)
                                .foregroundStyle(AppColors.actionText)
                            AppIcon.next.tinted(AppColors.textPrimary)
                                .accessibilityHidden(true)
                        }
                        .frame(minHeight: AppControlSize.minimumTapTarget)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(AppColors.textPrimary)
                .padding(AppSpacing.medium)
                .background(AppColors.card)
            }
        }
        .clipShape(.rect(cornerRadius: AppCornerRadius.listingCard))
    }

    // 주행거리, 트림, 옵션은 같은 라벨과 값 배치를 사용합니다.
    private func detail(_ label: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .foregroundStyle(AppColors.textSecondary)
                .frame(minWidth: 70, alignment: .leading)
            Text(value)
                .multilineTextAlignment(.leading)
        }
        .font(AppTypography.detail)
    }
}
