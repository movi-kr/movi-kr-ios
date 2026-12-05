import SwiftUI

// 차량 검색 흐름의 출발점입니다.
// 앱 시작 → 검색 시작 → 검색어 입력 → 매물 결과 순서로 화면을 연결합니다.
// 검색 시작의 매물 검색 버튼을 누르면 검색어 입력을 건너뛰고 전체 결과를 엽니다.
// struct는 화면을 만드는 타입이고, View를 채택하면 body에 화면 구성을 정의합니다.
struct ContentView: View {
    // enum은 이동 가능한 화면을 정해 둡니다. results에는 조회 조건과 이미 받아 둔 매물을 함께 담습니다.
    // 매물 배열 뒤의 ?는 옵셔널입니다. nil이면 결과 화면에서 직접 조회하고, 빈 배열이면 조회 결과가 0건입니다.
    private enum Route: Hashable {
        case keyword
        case vehiclePicker(VehiclePickerView.Step)
        case results(request: VehicleSearchRequest, listings: [VehicleListing]?)
    }

    // @State는 화면이 다시 그려져도 값을 보관합니다. private은 이 타입 안에서만 접근할 수 있다는 뜻입니다.
    // path는 열린 화면들의 배열입니다. append로 다음 화면을 열고 removeLast로 직전 화면에 돌아갑니다.
    @State private var path: [Route] = []
    // 검색어는 부모 화면에 보관해 결과에서 돌아와도 기존 입력을 수정할 수 있게 합니다.
    @State private var keyword = ""
    // 확정한 차종만 저장합니다. 선택 화면의 중간 단계는 path에만 남습니다.
    @State private var vehicleSelection: VehicleSelection = .all

    @State private var purchase = PurchaseConditions()
    @State private var editingConditions = false

    // 화면에 공통 조회 함수를 전달합니다. 실제 API에 연결할 때 이곳에서 조회 구현을 교체합니다.
    @Sendable
    private static func loadListings(_ request: VehicleSearchRequest) async throws -> VehicleSearchOutcome {
        // 지금은 예시 데이터 조회입니다. 180ms는 비동기 응답을 흉내 내는 값입니다.
        try await Task.sleep(for: .milliseconds(180))
        return VehicleSearchCatalog.search(request)
    }

    // body는 화면 구성을 계산하는 프로퍼티입니다. some View는 Swift가 내부의 구체적인 뷰 타입을 추론한다는 뜻입니다.
    var body: some View {
        // $path는 배열을 읽고 쓸 수 있는 Binding입니다. SwiftUI와 이 화면이 같은 경로를 공유합니다.
        NavigationStack(path: $path) {
            VehicleSearchStartView(
                resultCount: VehicleSearchCatalog.listings(for: vehicleSelection, purchase: purchase).count,
                vehicleSelection: vehicleSelection,
                onSearchKeyword: {
                    keyword = ""
                    path.append(.keyword)
                },
                purchase: purchase,
                onConditions: { editingConditions = true },
                onSelectModel: { path.append(.vehiclePicker(.manufacturer)) },
                onReset: { vehicleSelection = .all; purchase = PurchaseConditions() },
                onShowResults: {
                    let request = selectedRequest
                    path.append(.results(request: request, listings: nil))
                }
            )
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                destination(route)
                    .toolbar(.hidden, for: .navigationBar)
            }
        }
        .fullScreenCover(isPresented: $editingConditions) {
            PurchaseEditorView(initial: purchase, onClose: { editingConditions = false }) { updated in
                purchase = updated
                editingConditions = false
                if case .results = path.last {
                    path = [.results(request: selectedRequest, listings: nil)]
                }
            }
        }
    }

    private var selectedRequest: VehicleSearchRequest {
        if purchase != PurchaseConditions() { return .filtered(vehicleSelection, purchase) }
        return vehicleSelection == .all ? .all : .vehicle(vehicleSelection)
    }

    // @ViewBuilder는 분기마다 서로 다른 뷰를 반환할 수 있게 합니다.
    @ViewBuilder
    private func destination(_ route: Route) -> some View {
        switch route {
        case .vehiclePicker(let step):
            VehiclePickerView(
                step: step,
                onBack: goBack,
                onClose: { path.removeAll() },
                onNext: { path.append(.vehiclePicker($0)) },
                onSelect: { selection in
                    vehicleSelection = selection
                    path.removeAll()
                }
            )
        case .keyword:
            VehicleKeywordSearchView(
                // 자식 화면의 @Binding에 $keyword를 넘겨 두 화면이 같은 문자열을 쓰도록 합니다.
                keyword: $keyword,
                loadListings: Self.loadListings,
                onBack: goBack,
                onResults: { request, listings in
                    // 조회 도중 뒤로 갔다면 늦게 도착한 결과로 새 화면을 열지 않습니다.
                    guard path.last == .keyword else { return }
                    path.append(.results(request: request, listings: listings))
                }
            )
        case .results(let request, let listings):
            ListingSearchView(
                request: request,
                initialListings: listings,
                onEditConditions: { editingConditions = true },
                loadListings: Self.loadListings,
                onBack: goBack,
                // 결과가 0건일 때 조건을 초기화하면 검색어를 지우고 전체 목록으로 진입합니다.
                onReset: {
                    keyword = ""
                    vehicleSelection = .all
                    purchase = PurchaseConditions()
                    path = [.results(request: .all, listings: nil)]
                }
            )
        }
    }

    private func goBack() {
        if !path.isEmpty { path.removeLast() }
    }
}

// 같은 화면을 Xcode Canvas에서 라이트와 다크로 각각 확인합니다.
// 아래의 화면 모드 설정은 각 프리뷰에만 적용됩니다.
#Preview("MOVI 라이트") {
    ContentView()
        .preferredColorScheme(.light)
}
#Preview("MOVI 다크") {
    ContentView()
        .preferredColorScheme(.dark)
}
// 테스트 커밋
