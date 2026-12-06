// swift-tools-version: 6.0
import PackageDescription

// SwiftUI 없이 검색 규칙을 터미널에서 테스트합니다. 앱도 동일한 소스 파일을 컴파일합니다.
let package = Package(
    name: "MOVISearch",
    targets: [
        .target(name: "VehicleSearch", path: "Movi/Features/ListingSearch/Domain", resources: [.copy("SampleListings.json")]),
        .testTarget(name: "VehicleSearchTests", dependencies: ["VehicleSearch"])
    ]
)
