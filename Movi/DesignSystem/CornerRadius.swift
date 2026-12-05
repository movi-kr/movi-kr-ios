import SwiftUI

// Figma의 모서리 반경입니다. 숫자가 클수록 모서리가 더 둥글어집니다.
// 양끝이 완전히 둥근 칩과 하단 바에는 SwiftUI의 Capsule()을 사용합니다.
// RoundedRectangle 또는 .rect의 cornerRadius에 이 값을 넘기면 배경과 테두리의 둥근 정도를 맞출 수 있습니다.
enum AppCornerRadius {
    // 여러 화면에서 사용하는 공통 반경입니다.
    static let small: CGFloat = 8
    static let compact: CGFloat = 12
    static let medium: CGFloat = 16
    static let large: CGFloat = 20
    static let extraLarge: CGFloat = 24

    // 화면에서 용도를 알기 쉽도록 매물 카드와 검색 입력창에 이름을 붙였습니다.
    static let listingCard = extraLarge
    static let searchField: CGFloat = 14
}
