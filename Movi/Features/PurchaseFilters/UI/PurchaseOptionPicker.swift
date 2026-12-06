import SwiftUI

// 옵션 편집도 별도 초안을 갖습니다. 완료해야 조건 폼의 옵션 개수가 바뀝니다.
struct PurchaseOptionPicker: View {
    private enum Page {
        case groups, selected
        case group(PurchaseOptions.Group)
    }
    @State private var pages: [Page] = [.groups]
    @State private var ids: Set<String>
    let onClose: () -> Void
    let onDone: (Set<String>) -> Void

    init(initial: Set<String>, onClose: @escaping () -> Void, onDone: @escaping (Set<String>) -> Void) {
        _ids = State(initialValue: initial)
        self.onClose = onClose
        self.onDone = onDone
    }

    private var page: Page { pages.last ?? .groups }
    private var title: String {
        switch page {
        case .groups: "옵션 선택"
        case .selected: "선택한 옵션"
        case .group(let group): group.name
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            SearchScreenHeader(
                title: title, centered: true,
                onBack: {
                    if pages.count == 1 { onClose() } else { pages.removeLast() }
                }, onClose: onClose)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    switch page {
                    case .groups:
                        SearchChoices(operation: "options", name: "옵션 목록") {
                            Button {
                                pages.append(.selected)
                            } label: {
                                HStack {
                                    Text("선택한 옵션")
                                    Spacer()
                                    Text(ids.isEmpty ? "선택 안 함" : "\(ids.count)개 선택").foregroundStyle(
                                        AppColors.actionText)
                                    AppIcon.next.tinted(AppColors.textPrimary)
                                }.padding(.horizontal, 12).frame(minHeight: 52).background(
                                    AppColors.card, in: .rect(cornerRadius: 12))
                            }
                            Text("고른 옵션이 모두 확인된 매물을 찾아요.").font(AppTypography.detail)
                            VStack(spacing: 0) {
                                ForEach(PurchaseOptions.groups, id: \.name) { group in
                                    row(group.name, hint: group.hint) { pages.append(.group(group)) }
                                }
                            }.clipShape(.rect(cornerRadius: 12))
                            Button("옵션 전체 해제") { ids.removeAll() }.frame(minHeight: 44)
                        }
                    case .group(let group):
                        let groupIDs = Set(group.items.map(\.id))
                        let allSelected = groupIDs.isSubset(of: ids)
                        HStack {
                            Text("필요한 옵션을 모두 골라 주세요.").font(AppTypography.detail)
                            Spacer()
                            Button(allSelected ? "전체 해제" : "전체 선택") {
                                if allSelected { ids.subtract(groupIDs) } else { ids.formUnion(groupIDs) }
                            }.foregroundStyle(AppColors.actionText).frame(minHeight: 36)
                        }
                        VStack(spacing: 0) {
                            ForEach(group.items) { item in
                                let checked = ids.contains(item.id)
                                Button {
                                    if checked { ids.remove(item.id) } else { ids.insert(item.id) }
                                } label: {
                                    HStack {
                                        RoundedRectangle(cornerRadius: 4).strokeBorder(
                                            AppColors.borderControl, lineWidth: 2
                                        )
                                        .frame(width: 22, height: 22)
                                        .overlay { if checked { AppIcon.check.tinted(AppColors.actionText) } }
                                        Text(item.name)
                                        Spacer()
                                    }.padding(.horizontal, 14).frame(minHeight: 56).background(AppColors.card)
                                }.accessibilityAddTraits(checked ? .isSelected : [])
                                Divider()
                            }
                        }.clipShape(.rect(cornerRadius: 12))
                    case .selected:
                        if ids.isEmpty {
                            VStack(spacing: 8) {
                                AppBrand.emptyResultMark.resizable().scaledToFit().frame(
                                    width: 128, height: 128)
                                Text("아직 고른 옵션이 없어요")
                                Text("옵션 목록에서 원하는 장비를 골라 보세요.").font(AppTypography.detail)
                            }.frame(maxWidth: .infinity).containerRelativeFrame(.vertical)
                        } else {
                            ForEach(PurchaseOptions.groups, id: \.name) { group in
                                ForEach(group.items.filter { ids.contains($0.id) }) { item in
                                    row(item.name, hint: group.name) { pages.append(.group(group)) }
                                }
                            }
                        }
                    }
                }.padding(.horizontal, 24).padding(.top, 8)
            }
            switch page {
            case .groups: PurchaseFooter(title: "옵션 선택 완료") { onDone(ids) }
            case .selected: PurchaseFooter(title: "옵션 목록으로") { pages = [.groups] }
            case .group: PurchaseFooter(title: "다른 옵션도 고르기") { pages = [.groups] }
            }
        }
        .font(AppTypography.itemTitle).foregroundStyle(AppColors.textPrimary).buttonStyle(.plain)
        .ignoresSafeArea(.container, edges: .bottom).background(AppColors.canvas.ignoresSafeArea())
    }

    private func row(_ name: String, hint: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(name)
                    Text(hint).font(AppTypography.detail).foregroundStyle(AppColors.textSecondary)
                }
                Spacer()
                AppIcon.next.tinted(AppColors.textPrimary)
            }.padding(.horizontal, 12).frame(minHeight: 68).background(AppColors.card)
        }.overlay(alignment: .bottom) { Divider() }
    }
}
