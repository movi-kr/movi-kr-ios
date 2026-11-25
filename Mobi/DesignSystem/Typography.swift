//
//  Typography.swift
//  
//
//  Created by user on 11/21/26.
//

import SwiftUI

// 화면에서 재사용하는 글자 스타일입니다.
// Info.plist의 UIAppFonts가 폰트 파일을 등록하고, 아래 코드는 폰트의 PostScript 이름으로 굵기를 선택합니다.
// size는 기본 글자 크기이고, relativeTo는 사용자 글자 크기 설정에 따라 확대할 기준입니다.
enum AppTypography {
    // 화면 전체의 제목에 사용합니다.
    static let screenTitle: Font = .custom("PretendardVariable-Bold", size: 24, relativeTo: .title2)

    // 화면 안의 섹션 제목에 사용합니다.
    static let sectionTitle: Font = .custom("PretendardVariable-Bold", size: 17, relativeTo: .headline)

    // ‘매물 2대’처럼 검색 결과 수를 표시할 때 사용합니다.
    static let resultCount: Font = .custom("PretendardVariable-Medium", size: 16, relativeTo: .body)
}

