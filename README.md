# movi iOS

movi는 원하는 차종과 구매 조건에 맞는 차량 매물을 찾아보는 iPhone 앱입니다. 현재 개발 중인 핵심 기능은 **UC11 차량 검색**입니다. 검색 결과에서 현금 가격을 확인하고, 관심 있는 매물을 펼쳐 주행거리·트림·옵션을 살펴볼 수 있습니다.

## 앱에서 할 수 있는 일

| 기능 | 이용 방법 |
|---|---|
| 모델명으로 검색 | 검색창에 ‘아이오닉’을 입력한 뒤 모델명과 연식 범위를 보고 원하는 모델을 선택합니다. |
| 차종과 구매 조건으로 검색 | 제조사 → 모델 → 연식 순으로 선택하거나 가격·주행거리·옵션 조건을 설정합니다. 두 조건을 함께 적용할 수 있습니다. |
| 매물 목록과 상세 | 등록일이 최신인 매물부터 20건씩 확인합니다. 카드의 ‘간단히 보기’를 펼치고 ‘차량 상세 보기’를 눌러 상세 화면을 엽니다. |
| 홈·비교·마이페이지 | 로컬 예시 화면입니다. 하단 바에서 탭을 전환해 차량 미리보기, 두 차량 비교, 게스트 프로필을 확인할 수 있습니다. |

## 처음 실행하기

1. Mac에서 Xcode 27.2와 iOS 시뮬레이터 런타임을 준비합니다. CI도 Xcode 27.2를 사용합니다.
2. 저장소 루트에서 `open Movi.xcodeproj`를 실행합니다.
3. Xcode 상단에서 `Movi` 스킴과 iPhone 시뮬레이터를 선택하고 **⌘R**을 누릅니다.
4. 처음 열리는 검색 탭에서 조건 없이 매물 검색 버튼을 누르면 기본 목록을 볼 수 있습니다.

앱은 Swift와 SwiftUI로 작성했고, 테스트는 Swift Package Manager와 Swift Testing으로 실행합니다. 차량 데이터와 사진을 앱에 포함하므로 로컬 서버나 API 키 없이 검색 흐름을 확인할 수 있습니다. 앱 표시 이름 `movi`와 Pretendard 폰트 등록은 [Info.plist](Movi/Info.plist)에서 관리합니다.

## 검색 코드를 읽는 순서

[MyApp.swift](Movi/MyApp.swift)에서 앱을 시작합니다. [MainTabsView.swift](Movi/Navigation/MainTabsView.swift)가 탭을 선택하고, 검색 탭을 열면 [ListingSearchFlow.swift](Movi/Features/ListingSearch/UI/ListingSearchFlow.swift)가 검색어·구매 조건·화면 이동을 관리합니다.

| 기능 폴더 | 여기에 있는 코드 |
|---|---|
| [ListingSearch](Movi/Features/ListingSearch/) | 검색 시작 화면, 선택한 조건으로 결과를 여는 흐름, 조건을 조합해 매물을 조회하는 규칙 |
| [VehicleSelection](Movi/Features/VehicleSelection/) | 제조사·모델·연식 타입, 검색어로 모델을 찾는 화면, 제조사부터 차례로 고르는 화면 |
| [PurchaseFilters](Movi/Features/PurchaseFilters/) | 가격·주행거리·옵션 조건의 정의와 조건을 편집하는 화면 |
| [Listings](Movi/Features/Listings/) | 매물 한 건의 데이터 구조, 개발용 JSON, 매물 카드·사진·목록·상세 화면 |

예를 들어 모델 검색을 바꾸려면 [VehicleSelection/UI/Keyword](Movi/Features/VehicleSelection/UI/Keyword/)를 엽니다. React의 부모 컴포넌트처럼 `VehicleKeywordSearchView`가 입력과 선택을 연결하고, 자식인 `ModelCandidateList`는 전달받은 후보를 그립니다. 연식 범위를 만드는 규칙은 같은 기능의 [VehicleSelection.swift](Movi/Features/VehicleSelection/Model/VehicleSelection.swift)에 있습니다.

한 기능에서 쓰는 버튼과 카드는 그 화면 옆에 둡니다. 매물 목록과 상세가 함께 쓰는 사진은 [Listings/UI](Movi/Features/Listings/UI/)에 있습니다. 여러 기능에서 쓰는 검색 헤더와 초기화 버튼은 [Shared/SearchUI](Movi/Shared/SearchUI/), 앱 전체의 색상·폰트·간격은 [DesignSystem](Movi/DesignSystem/)에 있습니다.

`@State`는 화면이 기억하는 값입니다. `ListingSearchFlow`가 검색어를 `$keyword`로 전달하면 입력 화면은 `@Binding`으로 같은 값을 읽고 씁니다.

## UC11 구현과 자료 기준

검색어 입력 → 모델 후보 선택 → 적용한 구매 조건과 함께 조회합니다. 판매 종료 매물은 신규 검색에서 제외합니다. ‘간단히 보기’에서 ‘차량 상세 보기’를 누르면 같은 매물 ID의 정보를 엽니다. 홈·비교·마이페이지에는 탭 이동을 확인할 수 있는 로컬 화면이 있습니다.

- [SampleListings.json](Movi/Features/Listings/Fixtures/SampleListings.json)은 17개 차종의 가상 매물 27건입니다. 판매 종료 1건을 제외한 기본 검색 결과는 26건입니다. 연식·트림·주행거리·장착 옵션·판매 상태·가격은 개발용 조합입니다. 표기용 문자열과 필터 모두 같은 원 단위 정수 `cashWon`을 읽습니다.
- 제조사와 모델명은 공식 차종 목록을 참고했습니다. [현대자동차 모델](https://www.hyundai.com/kr/ko/e/menu-list) · [기아 승용](https://www.kia.com/kr/vehicles/sedan) · [기아 RV](https://www.kia.com/kr/vehicles/rv) · [기아 전기차](https://www.kia.com/kr/vehicles/ev)
- 아이오닉 5와 EV6는 기존 디자인 에셋을 사용합니다. 추가된 사진은 차종 대표 사진이며 촬영 차량의 연식·트림·색상은 개발용 매물과 다를 수 있습니다. 원본, 촬영자, 라이선스, 변환 내역은 앱 리소스에 보관합니다. [사진 출처](Movi/Resources/PhotoCredits.txt)
- 기획서의 F03·F04는 서버의 수동·CSV 등록, 행 단위 충돌 처리와 가격·판매 상태 이력을 다룹니다. 현재 iOS 목록·상세는 번들 안의 고정 데이터로 동작합니다. 서버 연동 후 상세 진입 사이의 가격 변경·종료·삭제 및 복귀 재조회 검증이 필요합니다.
- 검색 후보·제조사·모델·연식·옵션 사전은 로컬 조회입니다. 이전 비교 단계에서 넘어온 세대·트림 불일치 복구, 운영 환경의 성능 목표와 지원 기기 검증은 남아 있습니다. [UC11 기획서](https://app.notion.com/p/UC-11-427c3b08c7848126bd57da7bcbbdb684) · [UC11 시안](https://www.figma.com/design/bmOi1KseXE83kxhEdD6ZWY/MOVI?node-id=140-2011)

Xcode의 Scheme → Run → Arguments에 `-fail-list` 또는 `-fail-next`를 추가하면 첫 조회나 추가 조회 실패를 한 번 재현합니다. `-fail-candidates`, `-fail-manufacturer`, `-fail-model`, `-fail-year`, `-fail-options`도 같은 방식입니다. 다음 시도는 정상 처리되며 Release에서는 이 인자를 무시합니다.

## 테스트

프로젝트 루트에서 `swift test`를 실행합니다. [VehicleSearchTests.swift](Tests/VehicleSearchTests/VehicleSearchTests.swift)가 제조사·모델 검색, 공백 입력, 차종 없음과 매물 0건의 구분, 제조사·모델·연식 조건을 검증합니다.

## 브랜치와 GitHub Actions

기능 브랜치의 PR은 `develop`을 대상으로 올립니다. PR 본문에는 변경 이유와 리뷰어가 재현할 확인 절차를 적습니다. [공통 PR 템플릿](.github/pull_request_template.md)

`develop` 또는 `main`을 대상으로 PR을 열거나 갱신하면 **Checks → iOS build and tests**에서 결과를 볼 수 있습니다. 두 브랜치에 직접 반영된 커밋도 검사합니다. CI는 Xcode 27.2로 시뮬레이터용 앱을 빌드한 뒤 `swift test`를 실행합니다. 실패한 단계의 로그는 해당 체크에서 확인할 수 있습니다. [CI 워크플로](.github/workflows/ios-ci.yml)
