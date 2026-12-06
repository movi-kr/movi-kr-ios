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
