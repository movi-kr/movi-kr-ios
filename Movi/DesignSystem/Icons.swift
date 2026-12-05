import SwiftUI

// Figma 원본 SVG와 캔버스 크기를 연결합니다.
// 아이콘의 크기와 버튼의 터치 영역은 별개입니다. 버튼은 AppControlSize.minimumTapTarget을 사용하세요.
struct AppIcon {
    // assetName은 Assets.xcassets 안의 이름이고, size는 화면에 그릴 정사각형의 한 변 길이입니다.
    private let assetName: String
    private let size: CGFloat

    // 아이콘 이름과 크기는 이 파일의 static let에서 정합니다. 화면에서는 AppIcon.search.image처럼 가져옵니다.
    private init(_ assetName: String, size: CGFloat) {
        self.assetName = assetName
        self.size = size
    }

    // 버튼 레이블에 글자가 함께 있으면 아이콘에는 accessibilityHidden(true)를 붙일 수 있습니다.
    var image: some View {
        sizedImage(renderingMode: .original)
    }

    // 단색 아이콘은 윤곽만 사용해 라이트·다크 모드의 글자색이나 사진 위 글자색을 입힙니다.
    func tinted(_ color: Color) -> some View {
        sizedImage(renderingMode: .template)
            .foregroundStyle(color)
    }

    private func sizedImage(renderingMode: Image.TemplateRenderingMode) -> some View {
        Image(assetName)
            .renderingMode(renderingMode)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
    }

    // MARK: - 조작 아이콘 · 20pt

    // 뒤로가기
    static let back = Self("IconBack", size: 20)
    // 닫기
    static let close = Self("IconClose", size: 20)
    // 검색
    static let search = Self("IconSearch", size: 20)
    // 입력 지우기
    static let clear = Self("IconClear", size: 20)
    // 선택
    static let check = Self("IconCheck", size: 20)
    // 다음
    static let next = Self("IconNext", size: 20)
    // 펼치기
    static let down = Self("IconDown", size: 20)
    // 필터
    static let filter = Self("IconFilter", size: 20)
    // 도움말
    static let info = Self("IconInfo", size: 20)
    // 주의
    static let alert = Self("IconAlert", size: 20)
    // 다시 시도
    static let refresh = Self("IconRefresh", size: 20)
    // 확인 시각
    static let clock = Self("IconClock", size: 20)
    // 비교
    static let compare = Self("IconCompare", size: 20)
    // 비용
    static let receipt = Self("IconReceipt", size: 20)

    // MARK: - 차량 정보와 프로필 · 24pt

    // 차량
    static let car = Self("IconCar", size: 24)
    // 연식
    static let calendar = Self("IconCalendar", size: 24)
    // 주행거리
    static let gauge = Self("IconGauge", size: 24)
    // 연료
    static let fuel = Self("IconFuel", size: 24)
    // 차량 사진
    static let photo = Self("IconPhoto", size: 24)
    // 가격
    static let price = Self("IconPrice", size: 24)
    // 정렬
    static let sort = Self("IconSort", size: 24)
    // 자료 출처
    static let document = Self("IconDocument", size: 24)
    // 마이페이지
    static let profile = Self("IconProfile", size: 24)

    // MARK: - 고정 하단 탭 · 24pt

    // 홈 탭
    static let tabHome = Self("IconTabHome", size: 24)
    // 검색 탭
    static let tabSearch = Self("IconTabSearch", size: 24)
    // 비교 탭
    static let tabCompare = Self("IconTabCompare", size: 24)
    // 마이페이지 탭
    static let tabProfile = Self("IconTabProfile", size: 24)
    // 비교 탭 선택 화면의 홈 아이콘
    static let tabHomeWhileCompareSelected = Self("IconTabHomeWhileCompareSelected", size: 24)
    // 마이페이지 탭 선택 화면의 검색 아이콘
    static let tabSearchWhileProfileSelected = Self("IconTabSearchWhileProfileSelected", size: 24)
    // 마이페이지 탭 선택 화면의 비교 아이콘
    static let tabCompareWhileProfileSelected = Self("IconTabCompareWhileProfileSelected", size: 24)

    // MARK: - 연료 선택 일러스트 · 48pt

    // 휘발유 선택 일러스트
    static let fuelGasoline = Self("IconFuelGasoline", size: 48)
    // 디젤 선택 일러스트
    static let fuelDiesel = Self("IconFuelDiesel", size: 48)
    // 하이브리드 선택 일러스트
    static let fuelHybrid = Self("IconFuelHybrid", size: 48)
    // 전기 선택 일러스트
    static let fuelElectric = Self("IconFuelElectric", size: 48)
    // LPG 선택 일러스트
    static let fuelLPG = Self("IconFuelLPG", size: 48)
}

enum AppBrand {
    // UC11에서 검색 결과가 0대일 때 사용하는 투명 PNG입니다.
    static let emptyResultMark = Image("BrandMark")

    // 기본 워드마크는 원본 PNG 색을 유지합니다.
    // 어두운 표면에서는 Figma의 역상과 같이 같은 이미지의 윤곽에 브랜드 아이보리 색을 입힙니다.
    static func wordmark(onDarkSurface: Bool = false) -> some View {
        Image("BrandWordmark")
            .renderingMode(onDarkSurface ? .template : .original)
            .resizable()
            .scaledToFit()
            .foregroundStyle(AppColors.brandIvory)
    }
}
