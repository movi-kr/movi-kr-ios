import Testing
// 검색 앱과 동일한 검색 로직을 가져옵니다. 테스트는 UI 대신 입력과 결과를 직접 비교합니다.
@testable import VehicleSearch

struct VehicleSearchTests {
    @Test func manufacturerSelectionIncludesOnlyItsListings() {
        let selection = VehicleSelection.manufacturer(.hyundai)
        let rows = VehicleSearchCatalog.listings(for: selection)
        #expect(rows.contains { $0.id == "ioniq-5" })
        #expect(rows.allSatisfy { $0.manufacturer == "현대" })
    }

    @Test func selectionDistinguishesAllYearsFromAnEmptyYear() throws {
        let model = try #require(VehicleSearchCatalog.models(for: .hyundai).first)
        #expect(model.name == "아이오닉 5")
        #expect(model.years == [2024, 2023, 2022])
        #expect(VehicleSearchCatalog.search(.vehicle(.model(model, year: nil))).listingIDs == ["ioniq-5"])
        #expect(VehicleSearchCatalog.search(.vehicle(.model(model, year: 2023))).listingIDs == [])
        #expect(VehicleSearchCatalog.search(.vehicle(.model(model, year: 2022))).listingIDs == ["ioniq-5"])
    }

    @Test func selectingAllRestoresTheFullCatalog() {
        #expect(VehicleSearchCatalog.search(.vehicle(.all)) == VehicleSearchCatalog.search(.all))
    }

    // 인자를 여러 개 주면 같은 테스트가 검색어마다 한 번씩 실행됩니다.
    @Test(arguments: ["아이오닉", "현대", " 현대   아이오닉5\n"])
    func findsIoniqByModelOrManufacturer(_ input: String) throws {
        // #require는 검색 요청이 생성돼야 다음 검사를 진행합니다. #expect는 실제 매물 id가 예상과 같은지 확인합니다.
        let request = try #require(VehicleSearchRequest.fromInput(input))
        let result = VehicleSearchCatalog.search(request)
        guard case .listings(let listings) = result else {
            Issue.record("아이오닉 매물이 있어야 합니다.")
            return
        }
        #expect(listings.contains { $0.id == "ioniq-5" })
        #expect(listings.allSatisfy { $0.manufacturer == "현대" })
    }

    // 영문 대소문자와 글자 너비가 달라도 같은 모델을 찾는지 검사합니다.
    @Test(arguments: ["ev6", "기아", "ＥＶ６"])
    func findsEV6IgnoringCaseAndCharacterWidth(_ input: String) throws {
        let request = try #require(VehicleSearchRequest.fromInput(input))
        guard case .listings(let listings) = VehicleSearchCatalog.search(request) else {
            Issue.record("EV6 매물이 있어야 합니다.")
            return
        }
        #expect(listings.contains { $0.id == "ev6" })
        #expect(listings.allSatisfy { $0.manufacturer == "기아" })
    }

    // 공백으로는 검색 요청이 생성되지 않아야 합니다.
    @Test func blankInputDoesNotStartSearch() {
        #expect(VehicleSearchRequest.fromInput(" \t\n") == nil)
    }

    // 존재하지 않는 차종과 존재하지만 매물이 없는 차종을 별개의 결과로 확인합니다.
    @Test func unknownModelAndKnownModelWithNoListingsAreDifferent() {
        #expect(VehicleSearchCatalog.search(.keyword("아이오닉 99")) == .noMatchingModel)
        let model = VehicleModel(manufacturer: .hyundai, name: "아이오닉 5")
        #expect(VehicleSearchCatalog.search(.vehicle(.model(model, year: 2010))) == .listings([]))
    }

    #if DEBUG
    @Test func retryKeepsTheNextPageAvailable() async throws {
        let response = MockSearchResponse(arguments: ["-fail-next"])
        await #expect(throws: (any Error).self) { try await response.wait(for: "next") }
        try await response.wait(for: "next")
        let page = VehicleSearchCatalog.page(for: .all, offset: 20)
        #expect(!page.items.isEmpty)
    }
    #endif

    @Test func pagesCoverAllSearchableListingsOnce() {
        let first = VehicleSearchCatalog.page(for: .all, offset: 0)
        #expect(first.items.count == 20)
        #expect(first.nextOffset == 20)
        let second = VehicleSearchCatalog.page(for: .all, offset: 20)
        #expect(second.nextOffset == nil)
        let ids = (first.items + second.items).map(\.id)
        #expect(Set(ids).count == first.total)
        #expect(ids == VehicleSearchCatalog.listings(for: .all).map(\.id))
    }

    @Test func candidateYearsMatchTheDesignAndHandleMissingYears() {
        let models = VehicleSearchCatalog.candidates(for: "아이오닉")
        #expect(models.map(\.yearSummary) == ["2022~2024년식", "2023~2024년식"])
        #expect(VehicleModel(manufacturer: .kia, name: "K5", years: [2021]).yearSummary == "2021년식")
        #expect(VehicleModel(manufacturer: .kia, name: "K5").yearSummary == "연식 미확인")
    }

    @Test func candidatesAndCashPrice() {
        #expect(VehicleSearchCatalog.candidates(for: "ＥＶ６").map(\.name) == ["EV6"])
        #expect(VehicleSearchCatalog.candidates(for: "  ").isEmpty)
        let rows = VehicleSearchCatalog.listings(for: .all)
        #expect(rows.first { $0.id == "ev6" }?.price == "2,680만 원")
        #expect(rows.allSatisfy { $0.cashWon != nil && $0.imageName != nil })
        #expect(rows.allSatisfy { !$0.verifiedOptions.isEmpty && !$0.generation.isEmpty && $0.checkedAt != nil })
    }

    // 전체 조회의 매물 수가 시작 화면 버튼에 전달되는 수와 같은지 확인합니다.
    @Test func allListingsCountMatchesTheStartScreen() {
        guard case .listings(let listings) = VehicleSearchCatalog.search(.all) else {
            Issue.record("전체 매물이 있어야 합니다.")
            return
        }
        #expect(listings.allSatisfy { $0.status != .sold })
        #expect(listings.count == VehicleSearchCatalog.listingCount)
    }
}

private extension VehicleSearchOutcome {
    // nil은 차종 불일치, 빈 배열은 조회 성공 0건입니다.
    var listingIDs: [String]? {
        guard case .listings(let listings) = self else { return nil }
        return listings.map(\.id)
    }
}
