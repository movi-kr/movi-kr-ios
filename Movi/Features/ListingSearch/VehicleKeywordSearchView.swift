import SwiftUI

// 검색어를 입력하고 매물 조회를 요청합니다. 일치하는 차종이 없으면 이 화면에서 수정할 수 있습니다.
struct VehicleKeywordSearchView: View {
    // @Binding은 부모가 소유한 값에 대한 읽기·쓰기 연결입니다. 이 화면에 검색어를 따로 복사하지 않습니다.
    @Binding var keyword: String
    let loadListings: VehicleSearchLoader
    // 화면 이동은 부모가 맡습니다. 이 화면은 뒤로가기나 조회 완료 이벤트를 클로저로 전달합니다.
    let onBack: () -> Void
    let onResults: (VehicleSearchRequest, [VehicleListing]) -> Void

    // 예약 검색 한 건을 표현합니다. UUID로 같은 검색어를 다시 요청해도 서로 다른 요청으로 구분합니다.
    private struct Submission: Equatable {
        let request: VehicleSearchRequest
        let delay: Duration
        let id = UUID()
    }

    // 입력 중, 조회 중, 차종 없음, 실패는 각각 다른 화면 상태입니다. switch가 현재 상태에 맞는 안내를 표시합니다.
    private enum State {
        case editing
        case checking
        case noMatchingModel
        case failed
    }

    // nil이면 실행할 요청이 없습니다. 요청이 바뀌면 아래 task가 이전 작업을 취소하고 새 작업을 시작합니다.
    @State private var submission: Submission?
    @State private var state: State = .editing
    // focusRequested는 입력란에 초점을 줄지에 대한 요청이고, isFocused는 입력란이 알려준 현재 초점입니다.
    @State private var focusRequested = false
    @State private var isFocused = false

    var body: some View {
        VStack(spacing: 0) {
            SearchScreenHeader(title: "검색", onBack: onBack)
            ScrollView {
                VStack(spacing: AppSpacing.medium) {
                    searchField
                    switch state {
                    case .editing:
                        EmptyView()
                    case .checking:
                        ProgressView().accessibilityLabel("매물 확인 중")
                    case .noMatchingModel:
                        feedback(
                            title: "일치하는 차종이 없어요",
                            message: "모델명이나 철자를 다시 확인해 보세요.",
                            action: "검색어 수정",
                            perform: { focusRequested = true }
                        )
                    case .failed:
                        feedback(
                            title: "매물을 불러오지 못했어요",
                            message: "입력한 검색어로 다시 시도할 수 있어요.",
                            action: "다시 시도",
                            perform: submitImmediately
                        )
                    }
                }
                .padding(.horizontal, AppSpacing.large)
                .padding(.top, keyword.isEmpty ? 2 : AppSpacing.medium)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !isFocused {
                    VehicleSearchDock()
                        .padding(.horizontal, AppSpacing.large)
                        .padding(.bottom, AppSpacing.medium)
                }
            }
            .ignoresSafeArea(.container, edges: .bottom)
        }
        .background(AppColors.canvas.ignoresSafeArea())
        // 처음 들어오거나 결과에서 돌아오면 바로 입력할 수 있도록 초점을 요청합니다.
        .onAppear { focusRequested = true }
        // 작업의 id로 요청을 사용합니다. 사용자가 검색어를 바꾸면 SwiftUI가 이전 작업을 취소합니다.
        .task(id: submission) {
            guard let current = submission else { return }
            await search(current)
        }
        // 화면을 떠날 때 예약 검색을 지우고 키보드 초점을 해제합니다.
        .onDisappear {
            submission = nil
            focusRequested = false
        }
    }

    private var searchField: some View {
        HStack(spacing: AppSpacing.small) {
            AppIcon.search.tinted(AppColors.textPrimary)
                .onTapGesture { focusRequested = true }
                .accessibilityHidden(true)
            // 입력란은 글자 변경, 한글 조합 여부, 키보드의 검색 키 이벤트를 이 화면에 알려줍니다.
            KeywordTextField(
                text: $keyword,
                focusRequested: $focusRequested,
                isFocused: $isFocused,
                onEdit: edited,
                onSubmit: submitImmediately
            )
            .frame(maxWidth: .infinity, minHeight: AppControlSize.minimumTapTarget)

            // 글자가 있을 때만 지우기 버튼을 표시합니다. 지운 뒤에는 입력란에 초점을 돌려줍니다.
            if !keyword.isEmpty {
                Button {
                    keyword = ""
                    edited(isComposing: false)
                    focusRequested = true
                } label: {
                    AppIcon.clear.tinted(AppColors.textPrimary)
                        .frame(width: AppControlSize.minimumTapTarget, height: AppControlSize.minimumTapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("검색어 지우기")
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, AppSpacing.extraSmall)
        .frame(minHeight: AppControlSize.primaryHeight)
        .background(AppColors.card, in: .rect(cornerRadius: AppCornerRadius.compact))
        .overlay {
            RoundedRectangle(cornerRadius: AppCornerRadius.compact)
                .strokeBorder(isFocused ? AppColors.focusRing : AppColors.textSecondary, lineWidth: isFocused ? 1 : 1.5)
                .allowsHitTesting(false)
        }
    }

    // 안내 카드의 배치는 공통입니다. 호출하는 쪽에서 제목, 안내 문구, 버튼 동작을 넘깁니다.
    private func feedback(
        title: String,
        message: String,
        action: String,
        perform: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.compact) {
            Text(title).font(AppTypography.sectionTitle).foregroundStyle(AppColors.textPrimary)
            Text(message).font(AppTypography.body).foregroundStyle(AppColors.textSecondary)
            Button(action, action: perform)
                .font(AppTypography.label)
                .foregroundStyle(AppColors.actionText)
                .frame(minHeight: AppControlSize.minimumTapTarget)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.medium)
        .background(AppColors.card, in: .rect(cornerRadius: AppCornerRadius.medium))
    }

    private func edited(isComposing: Bool) {
        state = .editing
        // 조합 중인 한글은 아직 확정된 검색어가 아닙니다. 이전 예약 검색도 취소합니다.
        // 글자가 확정되면 550ms 동안 추가 입력을 기다립니다. 공백만 입력했다면 요청을 만들지 않습니다.
        submission = isComposing ? nil : VehicleSearchRequest.fromInput(keyword).map {
            Submission(request: $0, delay: .milliseconds(550))
        }
    }

    // 키보드 검색 키나 실패 안내의 다시 시도 버튼은 추가 대기 없이 조회를 예약합니다.
    private func submitImmediately() {
        submission = VehicleSearchRequest.fromInput(keyword).map { Submission(request: $0, delay: .zero) }
    }

    private func search(_ current: Submission) async {
        do {
            try await Task.sleep(for: current.delay)
            guard submission == current else { return }
            state = .checking
            // await 동안 사용자가 입력을 바꾸거나 뒤로 갈 수 있으므로 응답 후에도 같은 요청인지 다시 확인합니다.
            let outcome = try await loadListings(current.request)
            try Task.checkCancellation()
            guard submission == current else { return }
            submission = nil
            // 차종 자체가 없으면 입력 화면에 머무릅니다. 차종이 있고 매물이 0건이면 결과 화면이 0건을 보여줍니다.
            switch outcome {
            case .noMatchingModel:
                state = .noMatchingModel
                focusRequested = false
            case .listings(let listings):
                state = .editing
                focusRequested = false
                onResults(current.request, listings)
            }
        } catch is CancellationError {
            // 입력을 변경하거나 화면에서 나가면 이전 결과를 무시합니다.
        } catch {
            // 조회에 실패해도 검색어는 보관합니다. 다시 시도하면 같은 검색어로 요청할 수 있습니다.
            guard !Task.isCancelled, submission == current else { return }
            submission = nil
            state = .failed
            focusRequested = false
        }
    }
}
