import Foundation

// 조회 조건은 전체 매물 또는 검색어 중 하나입니다. keyword의 괄호 속 String이 입력 문자열입니다.
enum VehicleSearchRequest: Equatable, Hashable, Sendable {
    case all
    case keyword(String)
    case vehicle(VehicleSelection)
    case filtered(VehicleSelection, PurchaseConditions)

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
        case .filtered(let selection, let purchase):
            [selection == .all ? nil : selection.label, purchase.label].compactMap { $0 }.joined(
                separator: " · ")
        case .vehicle(let selection): selection == .all ? "전체 매물" : selection.label
        }
    }
}

// 차종을 찾지 못한 상태와 차종은 일치하지만 매물이 없을 수 있는 상태를 구분합니다.
enum VehicleSearchOutcome: Equatable, Sendable {
    case noMatchingModel
    case listings([VehicleListing])
}

// 입력 화면과 결과 화면이 사용하는 조회 함수의 타입입니다. await로 결과를 기다리고, 실패는 throws로 전달합니다.
struct ListingPage: Sendable {
    let items: [VehicleListing]
    let total: Int
    let nextOffset: Int?
}

typealias VehicleSearchLoader = @MainActor @Sendable (VehicleSearchRequest, Int) async throws -> ListingPage

// UI에서 독립된 로컬 예시 데이터와 검색 규칙입니다. 앱과 단위 테스트가 같은 파일을 사용합니다.
enum VehicleSearchCatalog {
    // 등록 시각이 같으면 ID로 순서를 고정해 다음 구간에서 같은 매물이 반복되지 않게 합니다.
    static let inventory = VehicleListing.samples.sorted {
        if $0.registeredAt == $1.registeredAt { return $0.id < $1.id }
        return $0.registeredAt > $1.registeredAt
    }

    private static let listings = inventory.filter { $0.status != .sold }

    // static을 붙여 카탈로그 객체를 따로 만들지 않고 타입 이름으로 접근합니다.
    static var listingCount: Int { listings.count }

    // Figma의 선택 목록입니다. 시안에 명시된 연식과 등록 매물의 연식을 합쳐 두 진입 경로가 공유합니다.
    private static let modelCatalog: [VehicleModel] =
        [
            VehicleModel(manufacturer: .hyundai, name: "아이오닉 5", years: [2024, 2023, 2022])
        ]
        + ["투싼", "쏘나타", "싼타페", "아반떼", "그랜저", "코나"].map {
            VehicleModel(manufacturer: .hyundai, name: $0)
        } + [
            VehicleModel(manufacturer: .hyundai, name: "아이오닉 6", years: [2024, 2023]),
            VehicleModel(manufacturer: .kia, name: "EV6", years: [2024, 2023])
        ]
        + ["EV3", "K5", "스포티지", "쏘렌토", "카니발", "EV9", "셀토스", "K8"].map {
            VehicleModel(manufacturer: .kia, name: $0)
        }

    static func models(for manufacturer: VehicleManufacturer) -> [VehicleModel] {
        modelCatalog.filter { $0.manufacturer == manufacturer }.map { model in
            var model = model
            let registeredYears = listings.filter { $0.name == model.fullName }.map(\.year)
            model.years = Set(model.years + registeredYears).sorted(by: >)
            return model
        }
    }

    static func listings(for selection: VehicleSelection, purchase: PurchaseConditions = PurchaseConditions())
        -> [VehicleListing]
    {
        listings.filter { selection.includes($0) && purchase.includes($0) }
    }

    // 로컬 자료는 등록 순서가 고정되어 있어 배열 위치를 다음 조회의 커서로 사용합니다.
    static func page(for request: VehicleSearchRequest, offset: Int) -> ListingPage {
        guard case .listings(let rows) = search(request) else {
            return ListingPage(items: [], total: 0, nextOffset: nil)
        }
        let start = min(max(0, offset), rows.count)
        let end = start + min(20, rows.count - start)
        return ListingPage(
            items: Array(rows[start..<end]), total: rows.count, nextOffset: end < rows.count ? end : nil)
    }

    static func search(_ request: VehicleSearchRequest) -> VehicleSearchOutcome {
        switch request {
        case .all:
            return .listings(listings)
        case .filtered(let selection, let purchase):
            return .listings(listings(for: selection, purchase: purchase))
        case .vehicle(let selection):
            return .listings(listings(for: selection))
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
            let knownModel = modelCatalog.contains { normalized($0.fullName).contains(query) }
            return knownModel ? .listings([]) : .noMatchingModel
        }
    }

    static func candidates(for input: String) -> [VehicleModel] {
        let query = normalized(input)
        guard !query.isEmpty else { return [] }
        return VehicleManufacturer.allCases.flatMap { models(for: $0) }
            .filter { normalized($0.fullName).contains(query) }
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
