import Foundation

// 입력 중에는 음수나 미완성 소수도 그대로 보관해 사용자가 고칠 수 있게 합니다.
struct PurchaseRange: Hashable, Sendable {
    var minimum = ""
    var maximum = ""

    // 만 원 단위 입력은 소수 네 자리까지 원 단위 정수로 변환합니다.
    // 문자열에서 직접 자릿수를 옮겨 부동소수점 반올림을 피합니다.
    private func parse(_ raw: String, budget: Bool) throws -> Int? {
        let input = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if input.isEmpty { return nil }
        if input.hasPrefix("-") { throw Invalid.negative }
        guard
            input.range(
                of: #"^(?:[0-9]+|[0-9]{1,3}(?:,[0-9]{3})+)(?:\.[0-9]+)?$"#, options: .regularExpression)
                != nil
        else { throw Invalid.format }
        let parts = input.replacingOccurrences(of: ",", with: "").components(separatedBy: ".")
        let fraction = parts.count == 2 ? parts[1] : ""
        if !budget && !fraction.isEmpty { throw Invalid.integer }
        if fraction.count > 4 { throw Invalid.precision }
        let digits =
            budget ? parts[0] + fraction + String(repeating: "0", count: 4 - fraction.count) : parts[0]
        guard let value = Int(digits) else { throw Invalid.overflow }
        return value
    }

    enum Invalid: String, Error {
        case negative = "0 이상의 값을 입력해 주세요."
        case format = "숫자로 입력해 주세요."
        case integer = "주행거리는 정수로 입력해 주세요."
        case precision = "예산은 소수점 네 자리까지 입력해 주세요."
        case overflow = "저장할 수 있는 숫자 범위를 넘었어요."
        case reversed = "최댓값을 최솟값 이상으로 입력해 주세요."
    }

    func bounds(budget: Bool) throws -> ClosedRange<Int>? {
        let low = try parse(minimum, budget: budget)
        let high = try parse(maximum, budget: budget)
        guard low != nil || high != nil else { return nil }
        guard low ?? 0 <= high ?? Int.max else { throw Invalid.reversed }
        return (low ?? 0)...(high ?? Int.max)
    }

    func error(budget: Bool) -> String? {
        do {
            _ = try bounds(budget: budget)
            return nil
        } catch let error as Invalid { return error.rawValue } catch { return Invalid.format.rawValue }
    }

    func label(unit: String) -> String? {
        switch (minimum.isEmpty, maximum.isEmpty) {
        case (true, true): nil
        case (false, true): "\(minimum)\(unit) 이상"
        case (true, false): "\(maximum)\(unit) 이하"
        case (false, false): "\(minimum)~\(maximum)\(unit)"
        }
    }
}

struct PurchaseConditions: Hashable, Sendable {
    var fuel = "전체"
    var mileage = PurchaseRange()
    var budget = PurchaseRange()
    var options: Set<String> = []

    var label: String {
        let names = PurchaseOptions.names(for: options)
        let optionLabel =
            names.count > 2 ? "\(names[0]) 외 \(names.count - 1)개" : names.joined(separator: ", ")
        let parts = [
            fuel == "전체" ? nil : fuel, mileage.label(unit: "km"),
            budget.label(unit: "만 원").map { "현금 " + $0 }, optionLabel.isEmpty ? nil : optionLabel,
        ].compactMap { $0 }
        return parts.isEmpty ? "제한 없음" : parts.joined(separator: " · ")
    }

    func includes(_ listing: VehicleListing) -> Bool {
        guard fuel == "전체" || fuel == listing.fuel, options.isSubset(of: listing.verifiedOptions) else {
            return false
        }
        do {
            if let km = try mileage.bounds(budget: false), !km.contains(listing.distanceKM) { return false }
            if let won = try budget.bounds(budget: true) {
                guard let cash = listing.cashWon, won.contains(cash) else { return false }
            }
            return true
        } catch { return false }
    }
}
