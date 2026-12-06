import SwiftUI

// 검색어를 입력하고 매물 조회를 요청합니다. 일치하는 차종이 없으면 이 화면에서 수정할 수 있습니다.
struct VehicleKeywordSearchView: View {
    // @Binding은 부모가 소유한 값에 대한 읽기·쓰기 연결입니다. 이 화면에 검색어를 따로 복사하지 않습니다.
    @Binding var keyword: String
    let onBack: () -> Void
    let onSelect: (VehicleModel) -> Void
    @State private var isComposing = false

    // 한글 조합이 끝난 문자열로만 후보를 찾고, 탭할 때 매물 조회를 실행합니다.
    private var candidates: [VehicleModel] {
        VehicleSearchCatalog.candidates(for: keyword)
    }

    // focusRequested는 입력란에 초점을 줄지에 대한 요청이고, isFocused는 입력란이 알려준 현재 초점입니다.
    @State private var focusRequested = false
    @State private var isFocused = false

    var body: some View {
        VStack(spacing: 0) {
            SearchScreenHeader(title: "검색", onBack: onBack)
            ScrollView {
                VStack(spacing: AppSpacing.medium) {
                    searchField
                    if !isComposing && !keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        SearchChoices(operation: "candidates", name: "모델 목록") {
                            if candidates.isEmpty {
                                Text("일치하는 모델이 없어요")
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                            ForEach(candidates, id: \.fullName) { model in
                                Button {
                                    onSelect(model)
                                } label: {
                                    HStack {
                                        Text(model.fullName)
                                        Spacer()
                                        AppIcon.next.tinted(AppColors.textSecondary)
                                    }
                                    .padding(.horizontal, AppSpacing.medium)
                                    .frame(minHeight: 48)
                                    .background(
                                        AppColors.card, in: .rect(cornerRadius: AppCornerRadius.compact))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .id(keyword)
                    }
                }
                .padding(.horizontal, AppSpacing.large)
                .padding(.top, keyword.isEmpty ? 2 : AppSpacing.medium)
            }
            .scrollDismissesKeyboard(.interactively)
            .preference(key: HideDockWhileTyping.self, value: isFocused)
            .ignoresSafeArea(.container, edges: .bottom)
        }
        .background(AppColors.canvas.ignoresSafeArea())
        // 처음 들어오거나 결과에서 돌아오면 바로 입력할 수 있도록 초점을 요청합니다.
        .onAppear { focusRequested = true }
        .onDisappear { focusRequested = false }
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
                onEdit: { isComposing = $0 },
                onSubmit: { focusRequested = false }
            )
            .frame(maxWidth: .infinity, minHeight: AppControlSize.minimumTapTarget)

            // 글자가 있을 때만 지우기 버튼을 표시합니다. 지운 뒤에는 입력란에 초점을 돌려줍니다.
            if !keyword.isEmpty {
                Button {
                    keyword = ""
                    isComposing = false
                    focusRequested = true
                } label: {
                    AppIcon.clear.tinted(AppColors.textPrimary)
                        .frame(
                            width: AppControlSize.minimumTapTarget, height: AppControlSize.minimumTapTarget
                        )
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
                .strokeBorder(
                    isFocused ? AppColors.focusRing : AppColors.textSecondary, lineWidth: isFocused ? 1 : 1.5
                )
                .allowsHitTesting(false)
        }
    }

}
