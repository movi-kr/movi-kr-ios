import Foundation

// 매물 한 건의 데이터입니다. 화면에 필요한 제조사, 모델, 연식, 가격, 이미지 이름을 담습니다.
// Identifiable 덕분에 SwiftUI가 각 매물의 id로 같은 카드를 추적할 수 있습니다.
struct VehicleListing: Identifiable, Hashable, Sendable {
    let id: String
    let manufacturer: String
    let model: String
    let year: Int
    let mileage: String
    let priceLabel: String
    let price: String
    let trim: String
    let imageName: String

    // 제조사와 모델을 합쳐 화면에 표시할 이름을 만듭니다.
    var name: String { "\(manufacturer) \(model)" }
}

// 조회 조건은 전체 매물 또는 검색어 중 하나입니다. keyword의 괄호 속 String이 입력 문자열입니다.
enum VehicleSearchRequest: Equatable, Hashable, Sendable {
    case all
    case keyword(String)

    // 화면에는 사용자가 입력한 표기를 유지하고, 검색에만 정규화된 값을 사용합니다.
    static func fromInput(_ input: String) -> Self? {
        let keyword = input.trimmingCharacters(in: .whitespacesAndNewlines)
        return keyword.isEmpty ? nil : .keyword(keyword)
    }

    // 현재 조회 조건을 결과 화면 칩에 표시할 문자열로 바꿉니다.
    var label: String {
        switch self {
        case .all: "전체 매물"
        case .keyword(let keyword): "검색어 · \(keyword)"
        }
    }
}

// 차종을 찾지 못한 상태와 차종은 일치하지만 매물이 없을 수 있는 상태를 구분합니다.
enum VehicleSearchOutcome: Equatable, Sendable {
    case noMatchingModel
    case listings([VehicleListing])
}

// 입력 화면과 결과 화면이 사용하는 조회 함수의 타입입니다. await로 결과를 기다리고, 실패는 throws로 전달합니다.
typealias VehicleSearchLoader = @MainActor @Sendable (VehicleSearchRequest) async throws -> VehicleSearchOutcome

// UI에서 독립된 로컬 예시 데이터와 검색 규칙입니다. 앱과 단위 테스트가 같은 파일을 사용합니다.
enum VehicleSearchCatalog {
    private static let listings: [VehicleListing] = [
        VehicleListing(
            id: "ioniq-5", manufacturer: "현대", model: "아이오닉 5", year: 2022,
            mileage: "46,200km", priceLabel: "현금 가격", price: "2,680만 원",
            trim: "롱레인지 · 전기", imageName: "ListingIoniq5"
        ),
        VehicleListing(
            id: "ev6", manufacturer: "기아", model: "EV6", year: 2023,
            mileage: "28,400km", priceLabel: "월 납입금", price: "월 38만 원",
            trim: "롱레인지 에어 · 전기", imageName: "ListingEV6"
        )
    ]

    // static을 붙여 카탈로그 객체를 따로 만들지 않고 타입 이름으로 접근합니다.
    static var listingCount: Int { listings.count }

    // 매물이 있는 차종의 이름은 위 매물에서 가져옵니다. 아래에는 매물이 없는 예시 차종만 둡니다.
    private static let modelsWithoutListings = [
        ("현대", "아이오닉 6"), ("현대", "투싼")
    ]

    static func search(_ request: VehicleSearchRequest) -> VehicleSearchOutcome {
        switch request {
        case .all:
            return .listings(listings)
        case .keyword(let keyword):
            let query = normalized(keyword)
            guard !query.isEmpty else { return .noMatchingModel }
            let matchingListings = listings.filter {
                matches(query, manufacturer: $0.manufacturer, model: $0.model)
            }
            if !matchingListings.isEmpty {
                return .listings(matchingListings)
            }

            // 검색어가 차종과 일치하는 경우만 조회 성공 0건으로 반환합니다.
            let knownModel = modelsWithoutListings.contains {
                matches(query, manufacturer: $0.0, model: $0.1)
            }
            return knownModel ? .listings([]) : .noMatchingModel
        }
    }

    private static func matches(_ query: String, manufacturer: String, model: String) -> Bool {
        normalized("\(manufacturer) \(model)").contains(query)
    }

    // 띄어쓰기와 대소문자, 전각 문자 차이를 검색에서 무시합니다. 화면에 표시하는 원래 검색어에는 영향이 없습니다.
    private static func normalized(_ text: String) -> String {
        text.split(whereSeparator: \.isWhitespace).joined()
            .folding(options: [.caseInsensitive, .widthInsensitive], locale: Locale(identifier: "ko_KR"))
    }
}
