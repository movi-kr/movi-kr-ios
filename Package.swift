// swift-tools-version: 6.0
import PackageDescription

// SwiftUI 없이 검색 규칙을 터미널에서 테스트합니다. 앱도 동일한 소스 파일을 컴파일합니다.
let package = Package(
    name: "MOVISearch",
    targets: [
        // 기능별 Model과 Data를 앱과 테스트에서 함께 사용합니다. SwiftUI 화면은 앱에서 빌드합니다.
        .target(
            name: "VehicleSearch",
            path: "Movi/Features",
            exclude: ["ListingSearch/UI", "Listings/UI", "PurchaseFilters/UI", "VehicleSelection/UI"],
            resources: [.copy("Listings/Fixtures/SampleListings.json")]
        ),
        .testTarget(name: "VehicleSearchTests", dependencies: ["VehicleSearch"])
    ]
)
