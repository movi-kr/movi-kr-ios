import Testing
@testable import VehicleSearch

struct PurchaseConditionTests {
    @Test func exactCashAndInclusiveMileage() throws {
        let amount = PurchaseRange(minimum: "2,000.1234", maximum: "")
        #expect(try amount.bounds(budget: true)?.lowerBound == 20_001_234)
        var conditions = PurchaseConditions()
        conditions.mileage = PurchaseRange(minimum: "46200", maximum: "46200")
        conditions.budget = PurchaseRange(minimum: "2680", maximum: "2680")
        #expect(VehicleSearchCatalog.listings(for: .all, purchase: conditions).map(\.id) == ["ioniq-5"])
        #expect(VehicleSearchCatalog.listings(for: .manufacturer(.kia), purchase: conditions).isEmpty)
        conditions.mileage = PurchaseRange()
        conditions.budget = PurchaseRange(maximum: "3000")
        let matches = VehicleSearchCatalog.listings(for: .all, purchase: conditions)
        #expect(matches.contains { $0.id == "ev6" })
        #expect(matches.allSatisfy { ($0.cashWon ?? Int.max) <= 30_000_000 })
    }

    @Test func invalidNumbersBlockApply() {
        for input in ["-1", "abc", "3,50", "100000000000000000000", "1.23456"] {
            #expect(PurchaseRange(minimum: input).error(budget: true) != nil)
        }
        #expect(PurchaseRange(minimum: "1.5").error(budget: false) != nil)
        #expect(PurchaseRange(minimum: "3500", maximum: "2000").error(budget: true) != nil)
        #expect(PurchaseRange().error(budget: false) == nil)
    }

    @Test func onlyVerifiedOptionsMatch() {
        var purchase = PurchaseConditions()
        purchase.options = ["rear_camera"]
        #expect(VehicleSearchCatalog.listings(for: .all, purchase: purchase).contains { $0.id == "ev6" })
        purchase.options.insert("seat_heat")
        let both = VehicleSearchCatalog.listings(for: .all, purchase: purchase)
        #expect(both.contains { $0.id == "ioniq-5" })
        #expect(!both.contains { $0.id == "ev6" })
        purchase.options.insert("surround_view")
        #expect(VehicleSearchCatalog.listings(for: .all, purchase: purchase).isEmpty)
        #expect(Set(PurchaseOptions.groups.flatMap(\.items).map(\.id)).count == 64)
        purchase = PurchaseConditions(fuel: "디젤", options: ["surround_view"])
        #expect(VehicleSearchCatalog.search(.filtered(.all, purchase)) == .listings([]))
    }
}
