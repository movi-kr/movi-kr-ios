# MOVI iOS

`Movi.xcodeproj`를 Xcode에서 열고 `Movi` 스킴과 iPhone 시뮬레이터를 선택해 실행합니다. 홈 화면에 표시되는 앱 이름은 `Movi/Info.plist`의 `CFBundleDisplayName`에 있습니다.

## 검색 코드를 읽는 순서

| 파일 또는 폴더 | 맡은 일 |
|---|---|
| [MyApp.swift](Movi/MyApp.swift) | 앱의 첫 창에서 `ContentView`를 보여줍니다. |
| [ContentView.swift](Movi/ContentView.swift) | 검색어와 열린 화면을 기억하고, 각 화면에 매물 조회 함수를 전달합니다. |
| [ListingSearch/](Movi/Features/ListingSearch/) | 검색 시작, 검색어 입력, 매물 결과 화면이 있습니다. 화면에서 사용하는 버튼과 카드는 `Components/`에 있습니다. |
| [VehicleSearchCatalog.swift](Movi/Features/ListingSearch/Domain/VehicleSearchCatalog.swift) | 차량 데이터와 검색 규칙을 담습니다. 검색 결과를 화면에 표시하는 방식은 각 화면에서 결정합니다. |
| [DesignSystem/](Movi/DesignSystem/) | 화면에서 공유하는 색상, 폰트, 간격, 아이콘을 정의합니다. |

`@State`는 화면이 기억하는 값입니다. `ContentView`의 검색어를 입력 화면에서도 고칠 수 있게 `$keyword`로 전달하면 입력 화면이 `@Binding`으로 같은 값을 읽고 씁니다. 버튼의 동작은 부모 화면이 클로저로 전달합니다.

현재 검색은 앱에 들어 있는 예시 데이터를 사용합니다. 서버를 연결할 때는 `ContentView`의 `loadListings`와 시작 화면의 전체 매물 수를 API 응답에 연결합니다. 앱에서 아직 연결하지 않은 흐름은 구매 조건 편집과 다른 하단 탭입니다. 모델로 찾기는 로컬 예시 목록에서 제조사·모델·연식을 선택합니다.

## 테스트

프로젝트 루트에서 `swift test`를 실행합니다. [VehicleSearchTests.swift](Tests/VehicleSearchTests/VehicleSearchTests.swift)가 제조사·모델 검색, 공백 입력, 차종 없음과 매물 0건의 구분, 제조사·모델·연식 조건을 검증합니다.
