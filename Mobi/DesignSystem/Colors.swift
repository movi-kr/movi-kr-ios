import SwiftUI

// Color에 전달하는 이름은 Assets.xcassets에 등록한 Color Set 이름입니다.
// SwiftUI는 각 Color Set에 등록된 라이트·다크 값 중 화면 모드에 맞는 값을 사용합니다.
enum AppColors {
    // 화면 전체 배경에 사용하는 색상입니다.
    static let canvas = Color("SurfaceCanvas")

    // 제목과 본문처럼 주요 내용을 표시하는 글자색입니다.
    static let textPrimary = Color("TextPrimary")
}
