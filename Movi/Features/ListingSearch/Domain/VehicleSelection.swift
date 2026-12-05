enum VehicleManufacturer: String, CaseIterable, Hashable, Sendable {
    case hyundai = "현대"
    case kia = "기아"
}

struct VehicleModel: Hashable, Sendable {
    let manufacturer: VehicleManufacturer
    let name: String
    var years: [Int] = []

    var fullName: String { "\(manufacturer.rawValue) \(name)" }
}

// 연식이 nil이면 해당 모델의 모든 연식을 포함합니다.
enum VehicleSelection: Hashable, Sendable {
    case all
    case manufacturer(VehicleManufacturer)
    case model(VehicleModel, year: Int?)

    var label: String {
        switch self {
        case .all:
            "전체"
        case .manufacturer(let manufacturer):
            manufacturer.rawValue
        case .model(let model, let year):
            if let year {
                "\(model.fullName) · \(year)년"
            } else {
                model.fullName
            }
        }
    }

    func includes(_ listing: VehicleListing) -> Bool {
        switch self {
        case .all:
            true
        case .manufacturer(let manufacturer):
            listing.manufacturer == manufacturer.rawValue
        case .model(let model, let year):
            listing.manufacturer == model.manufacturer.rawValue && listing.model == model.name
                && (year == nil || listing.year == year)
        }
    }
}
