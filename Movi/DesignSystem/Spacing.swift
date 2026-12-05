import SwiftUI

// Figma의 공통 간격입니다. SwiftUI에서는 같은 숫자를 포인트(pt) 단위로 사용합니다.
// HStack의 spacing에는 요소 사이 간격을, padding에는 뷰 안쪽 여백을 지정합니다.
// static let으로 정의한 값을 AppSpacing.medium처럼 바로 가져옵니다. 숫자를 바꾸면 이 간격을 쓰는 화면에 같이 적용됩니다.
enum AppSpacing {
    static let extraSmall: CGFloat = 4
    static let small: CGFloat = 8
    static let compact: CGFloat = 12
    static let medium: CGFloat = 16
    static let large: CGFloat = 24
    static let extraLarge: CGFloat = 32
    static let doubleExtraLarge: CGFloat = 48
}
