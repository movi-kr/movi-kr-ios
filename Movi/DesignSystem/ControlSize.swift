import SwiftUI

// Figma의 공통 조작 규격입니다. 단위는 pt입니다.
enum AppControlSize {
    // 버튼의 겉모양이 더 작아도 실제로 누를 수 있는 영역은 이 크기를 확보합니다.
    static let minimumTapTarget: CGFloat = 44

    // 검색 입력창과 주요 버튼에 사용하는 기본 높이입니다.
    static let primaryHeight: CGFloat = 52

    // 키보드로 이동할 때 현재 조작 위치를 표시하는 테두리 두께입니다.
    static let focusRingWidth: CGFloat = 2
}
