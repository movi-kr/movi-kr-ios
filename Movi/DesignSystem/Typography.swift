

import SwiftUI

// Info.plist의 UIAppFonts가 Pretendard 파일을 등록합니다.
// Font.custom은 PostScript 이름으로 굵기를 선택합니다. relativeTo는 큰 글자 설정의 확대 기준입니다.
// 주석의 줄높이는 Figma 기준입니다. 이 Font 값은 글꼴·굵기·크기를 지정하며 줄높이는 뷰에서 조정합니다.
// SwiftUI에서 .font(AppTypography.body)처럼 사용합니다. 부모 뷰에 지정하면 자식 텍스트에 기본값으로 전달됩니다.
enum AppTypography {
    // 화면 제목 · 24pt / 줄높이 32pt / Bold
    static let screenTitle: Font = .custom("PretendardVariable-Bold", size: 24, relativeTo: .title2)

    // 섹션 제목 · 17pt / 줄높이 24pt / Bold
    static let sectionTitle: Font = .custom("PretendardVariable-Bold", size: 17, relativeTo: .headline)

    // 매물 카드 차명 · 18pt / 줄높이 26pt / Bold
    static let listingTitle: Font = .custom("PretendardVariable-Bold", size: 18, relativeTo: .headline)

    // 모델 선택 행 등 항목 제목 · 16pt / 줄높이 24pt / Medium
    static let itemTitle: Font = .custom("PretendardVariable-Medium", size: 16, relativeTo: .body)

    // ‘매물 2대’ 같은 결과 수는 항목 제목과 같은 스타일을 사용합니다.
    static let resultCount = itemTitle

    // 매물 금액 · 22pt / 줄높이 30pt / Bold
    static let price: Font = .custom("PretendardVariable-Bold", size: 22, relativeTo: .title2)

    // 기본 본문 · 15pt / 줄높이 22pt / Regular
    static let body: Font = .custom("PretendardVariable-Regular", size: 15, relativeTo: .body)

    // 버튼과 선택 칩 레이블 · 14pt / 줄높이 20pt / Medium
    static let label: Font = .custom("PretendardVariable-Medium", size: 14, relativeTo: .callout)

    // 연식·주행거리 같은 보조 정보 · 13pt / 줄높이 20pt / Regular
    static let detail: Font = .custom("PretendardVariable-Regular", size: 13, relativeTo: .footnote)

    // 검색 후보 행의 연식 · 14pt Regular
    static let modelYear: Font = .custom("PretendardVariable-Regular", size: 14, relativeTo: .callout)

    // 짧은 보조 레이블과 단위 · 12pt / 줄높이 18pt / Medium
    static let caption: Font = .custom("PretendardVariable-Medium", size: 12, relativeTo: .caption)
}

