import SwiftUI

// Figma의 색상 이름, 용도, 라이트·다크 값을 함께 적었습니다.
// 실제 색상과 불투명도는 Assets.xcassets에서 관리하며 SwiftUI가 화면 모드에 맞는 값을 선택합니다.
// 예를 들어 AppColors.canvas는 화면 배경색입니다. 화면은 용도에 해당하는 이름으로 색을 선택합니다.
enum AppColors {
    // MARK: - 배경

    // surface/canvas · 화면 전체 배경. 라이트 #F3F4F8 / 다크 #14151A
    static let canvas = Color("SurfaceCanvas")

    // surface/card · 카드·입력창·오버레이 배경. 라이트 #FFFFFF / 다크 #22242C
    static let card = Color("SurfaceCard")

    // surface/subtle · 보조 영역과 비교 표 머리 배경. 라이트 #E9EBF2 / 다크 #30323C
    static let surfaceSubtle = Color("SurfaceSubtle")

    // surface/disabled · 비활성 컨트롤 배경. 라이트 #E4E5EA / 다크 #373942
    static let surfaceDisabled = Color("SurfaceDisabled")

    // MARK: - 글자

    // text/primary · 제목·금액·본문의 기본 글자색. 라이트 #20212C / 다크 #F7F7FC
    static let textPrimary = Color("TextPrimary")

    // text/secondary · 연식·단위·보조 본문 글자색. 라이트 #4C5062 / 다크 #D9DBE6
    static let textSecondary = Color("TextSecondary")

    // text/muted · 출처·확인 시점·힌트 글자색. 라이트 #626577 / 다크 #B7BACA
    static let textMuted = Color("TextMuted")

    // text/disabled · 비활성 컨트롤 글자색. 라이트 #6E7180 / 다크 #ACAEBB
    static let textDisabled = Color("TextDisabled")

    // MARK: - 테두리

    // border/subtle · 구분선과 카드 테두리. 라이트 #DCE0E9 / 다크 #3B3D49
    static let borderSubtle = Color("BorderSubtle")

    // border/control · 입력창과 선택 컨트롤 테두리. 라이트 #85899A / 다크 #9498AA
    static let borderControl = Color("BorderControl")

    // MARK: - 버튼·선택·포커스

    // action/primary · 주요 버튼 배경. 라이트 #4E52B2 / 다크 #BFBEFF
    static let actionPrimary = Color("ActionPrimary")

    // action/pressed · 주요 버튼을 누르는 동안의 배경. 라이트 #373C93 / 다크 #AEACF3
    static let actionPressed = Color("ActionPressed")

    // action/on-primary · 주요 버튼 배경 위의 글자와 아이콘. 라이트 #FFFFFF / 다크 #242056
    static let actionOnPrimary = Color("ActionOnPrimary")

    // action/text · 텍스트 버튼과 선택 레이블. 라이트 #4448A2 / 다크 #C7C7FF
    static let actionText = Color("ActionText")

    // selection/surface · 선택된 조건의 배경. 라이트 #E5E5FF / 다크 #3A3959
    static let selectionSurface = Color("SelectionSurface")

    // focus/ring · 키보드 포커스 표시. 라이트 #5B50CB / 다크 #D1C8FF
    static let focusRing = Color("FocusRing")

    // MARK: - 상태

    // status/success-text · 판매 중·성공 상태 글자색. 라이트 #226548 / 다크 #A5DBBA
    static let statusSuccessText = Color("StatusSuccessText")

    // status/success-surface · 성공 상태 칩 배경. 라이트 #E2F3E8 / 다크 #2D4236
    static let statusSuccessSurface = Color("StatusSuccessSurface")

    // status/error-text · 오류 문구와 아이콘. 라이트 #A13A48 / 다크 #FFB5BD
    static let statusErrorText = Color("StatusErrorText")

    // status/error-surface · 오류 상태 칩 배경. 라이트 #FCE9EB / 다크 #4D323A
    static let statusErrorSurface = Color("StatusErrorSurface")

    // status/info-text · 참고 안내 글자색. 라이트 #355B91 / 다크 #B8D3FF
    static let statusInfoText = Color("StatusInfoText")

    // status/info-surface · 참고 안내 배경. 라이트 #E8EFFB / 다크 #303D58
    static let statusInfoSurface = Color("StatusInfoSurface")

    // state/skeleton · 데이터를 불러올 때 표시하는 스켈레톤. 라이트 #DDE0EA / 다크 #3A3C47
    static let skeleton = Color("StateSkeleton")

    // MARK: - 브랜드

    // brand/ivory · 브랜드 그래픽의 차량 면. 라이트 #FFF4DE / 다크 #FFF4DE
    static let brandIvory = Color("BrandIvory")

    // brand/ink · 브랜드 그래픽의 먹색. 라이트 #183C35 / 다크 #153730
    static let brandInk = Color("BrandInk")

    // MARK: - 유리 재질과 사진

    // material/glass · 고정 도구의 반투명 유리 바탕. 라이트 #F8F9FF · 64% / 다크 #353641 · 71%
    static let materialGlass = Color("MaterialGlass")

    // material/edge · 유리 가장자리. 라이트 #FFFFFF · 58% / 다크 #DADDF6 · 40%
    static let materialEdge = Color("MaterialEdge")

    // media/on-photo · 사진 위의 글자와 아이콘. 라이트 #FFFFFF / 다크 #FFFFFF
    static let mediaOnPhoto = Color("MediaOnPhoto")

    // media/shade · 차량 사진에 음영을 얹을 때 쓰는 색. 라이트 #11151F / 다크 #11151F
    static let mediaShade = Color("MediaShade")

    // material/lens · 반투명 렌즈 바탕. 라이트 #DAD9FF · 68% / 다크 #515276 · 72%
    static let materialLens = Color("MaterialLens")

    // material/photo-control · 사진 위 조작 버튼의 반투명 배경. 라이트 #151924 · 49% / 다크 #151924 · 49%
    static let materialPhotoControl = Color("MaterialPhotoControl")

    // MARK: - 고정 하단 바

    // material/dock-smoke · 고정 하단 바의 흑연색 유리 바탕. 라이트 #212127 · 79% / 다크 #1D1D23 · 82%
    static let dockSmoke = Color("MaterialDockSmoke")

    // material/dock-rim · 고정 하단 바의 테두리. 라이트 #FFFFFF · 56% / 다크 #FFFFFF · 32%
    static let dockRim = Color("MaterialDockRim")

    // material/dock-selected · 고정 하단 바의 선택된 탭 배경. 라이트 #FFFFFF · 22% / 다크 #FFFFFF · 23%
    static let dockSelected = Color("MaterialDockSelected")
}
