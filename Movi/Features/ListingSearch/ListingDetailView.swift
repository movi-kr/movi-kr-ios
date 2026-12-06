import SwiftUI

// 사진이 없는 차종에 다른 차종의 사진이 붙지 않도록 같은 대체 표시를 씁니다.
struct ListingPhoto: View {
    let listing: VehicleListing

    var body: some View {
        if let asset = listing.imageName {
            Image(asset).resizable().scaledToFill()
        } else {
            ZStack {
                Color(.darkGray)
                Text("등록 사진 없음").font(AppTypography.detail).foregroundStyle(.white)
            }
        }
    }
}

struct ListingDetailView: View {
    let listing: VehicleListing?
    let onBack: () -> Void

    var body: some View {
        ScrollView {
            if let listing {
                VStack(alignment: .leading, spacing: AppSpacing.medium) {
                    VStack(alignment: .leading, spacing: AppSpacing.compact) {
                        Button(action: onBack) {
                            HStack {
                                AppIcon.back.tinted(.white)
                                Text("차량 상세")
                            }.frame(minHeight: 44)
                        }
                        .accessibilityLabel("뒤로가기")
                        Spacer()
                        Text(listing.name).font(AppTypography.listingTitle)
                        Text(listing.price).font(AppTypography.price)
                    }
                    .foregroundStyle(.white)
                    .padding(20)
                    .frame(maxWidth: .infinity, minHeight: 304, alignment: .leading)
                    .background {
                        GeometryReader { geo in
                            ListingPhoto(listing: listing)
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                                .overlay {
                                    LinearGradient(
                                        colors: [.black.opacity(0.55), .clear, .black.opacity(0.85)],
                                        startPoint: .top, endPoint: .bottom)
                                }
                        }
                    }

                    VStack(alignment: .leading, spacing: AppSpacing.medium) {
                        HStack {
                            Text(listing.status.rawValue)
                            Spacer()
                            if let url = listing.photoSource {
                                Link("사진 출처", destination: url)
                            }
                        }.font(AppTypography.detail)
                        section("차량 정보") {
                            LabeledContent("주행거리", value: listing.mileage)
                            LabeledContent("연식", value: "\(listing.year)년식")
                            LabeledContent("연료", value: listing.fuel)
                            LabeledContent("트림", value: listing.trim)
                            LabeledContent("세대", value: listing.generation)
                        }
                        section("주요 옵션") { Text(listing.optionNames) }
                        section("자료 정보") {
                            LabeledContent("매물 ID", value: listing.id)
                            LabeledContent("확인 시점", value: listing.checkedAt ?? "미확인")
                        }
                    }
                    .padding(.horizontal, AppSpacing.medium)
                }
            } else {
                SearchScreenHeader(title: "차량 상세", onBack: onBack)
                Text("이 매물을 열 수 없어요.")
            }
        }
        .foregroundStyle(AppColors.textPrimary)
        .ignoresSafeArea(.container, edges: .bottom)
        .background(AppColors.canvas.ignoresSafeArea())
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.medium) {
            Text(title).font(AppTypography.sectionTitle)
            content().font(AppTypography.body)
        }
        .padding(AppSpacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.card, in: .rect(cornerRadius: AppCornerRadius.medium))
    }
}
