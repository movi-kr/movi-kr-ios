import Foundation

// 검색과 상세가 같은 원 단위 가격을 읽습니다. nil은 아직 가격을 모르는 경우입니다.
struct VehicleListing: Identifiable, Hashable, Sendable, Decodable {
    enum Status: String, Decodable {
        case available = "판매 중"
        case sold = "판매 종료"
        case unknown = "미확인"
    }

    let id: String
    let manufacturer: String
    let model: String
    let year: Int
    let fuel: String
    let generation: String
    let photoSource: URL?
    let trim: String
    let distanceKM: Int
    let cashWon: Int?
    let status: Status
    let registeredAt: String
    let checkedAt: String?
    let imageName: String?
    let verifiedOptions: Set<String>

    var name: String { "\(manufacturer) \(model)" }
    var mileage: String { "\(Self.number(distanceKM))km" }

    var price: String {
        guard let cashWon else { return "가격 미확인" }
        if cashWon > 0 && cashWon.isMultiple(of: 10_000) {
            return "\(Self.number(cashWon / 10_000))만 원"
        }
        return "\(Self.number(cashWon))원"
    }

    var optionNames: String {
        let names = PurchaseOptions.names(for: verifiedOptions)
        return names.isEmpty ? "아직 등록된 옵션 정보가 없어요." : names.joined(separator: ", ")
    }

    private static func number(_ value: Int) -> String {
        value.formatted(.number.locale(Locale(identifier: "ko_KR")))
    }

    static let samples: [Self] = {
        #if SWIFT_PACKAGE
            let bundle = Bundle.module
        #else
            let bundle = Bundle.main
        #endif
        // 앱과 테스트 모두 같은 파일을 사용합니다. 패키징 오류는 빈 검색 결과와 구분합니다.
        guard let url = bundle.url(forResource: "SampleListings", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let rows = try? JSONDecoder().decode([Self].self, from: data)
        else {
            preconditionFailure("샘플 매물 JSON의 위치와 형식을 확인하세요.")
        }
        return rows
    }()
}
