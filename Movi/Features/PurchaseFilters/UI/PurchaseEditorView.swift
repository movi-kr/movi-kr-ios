import SwiftUI

// 부모가 보관한 조건을 복사해 편집하고 '조건 적용'을 눌렀을 때만 돌려줍니다.
struct PurchaseEditorView: View {
    @State private var draft: PurchaseConditions
    @State private var editingOptions = false
    let onClose: () -> Void
    let onApply: (PurchaseConditions) -> Void

    init(
        initial: PurchaseConditions, onClose: @escaping () -> Void,
        onApply: @escaping (PurchaseConditions) -> Void
    ) {
        _draft = State(initialValue: initial)
        self.onClose = onClose
        self.onApply = onApply
    }

    private var valid: Bool {
        draft.mileage.error(budget: false) == nil && draft.budget.error(budget: true) == nil
    }

    var body: some View {
        if editingOptions {
            PurchaseOptionPicker(initial: draft.options, onClose: { editingOptions = false }) { ids in
                draft.options = ids
                editingOptions = false
            }
        } else {
            VStack(spacing: 0) {
                HStack {
                    Text("조건 고르기").font(AppTypography.sectionTitle)
                    Spacer()
                    Button(action: onClose) {
                        AppIcon.close.tinted(AppColors.textPrimary)
                            .frame(width: 44, height: 44)
                            .overlay { Circle().strokeBorder(AppColors.borderSubtle) }
                    }.accessibilityLabel("닫기")
                }
                .padding(.horizontal, 20).frame(height: 72)
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(spacing: 8) {
                            HStack {
                                Text("차량 연료").font(AppTypography.sectionTitle)
                                Spacer()
                                Button("전체 해제") { draft = PurchaseConditions() }
                                    .font(AppTypography.detail).foregroundStyle(AppColors.actionText)
                            }.frame(minHeight: 44)
                            LazyVGrid(
                                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                                spacing: 8
                            ) {
                                ForEach(["전체", "휘발유", "디젤", "하이브리드", "전기", "LPG"], id: \.self) { fuel in
                                    let selected = draft.fuel == fuel
                                    Button {
                                        draft.fuel = fuel
                                    } label: {
                                        HStack(spacing: 4) {
                                            if selected { AppIcon.check.tinted(AppColors.actionText) }
                                            Text(fuel)
                                        }
                                        .frame(maxWidth: .infinity, minHeight: 44)
                                        .background(
                                            selected ? AppColors.selectionSurface : AppColors.card,
                                            in: Capsule()
                                        )
                                        .overlay {
                                            Capsule().strokeBorder(
                                                selected ? AppColors.actionPrimary : AppColors.borderSubtle)
                                        }
                                    }
                                    .accessibilityAddTraits(selected ? .isSelected : [])
                                }
                            }
                        }
                        PurchaseRangeFields(title: "누적 주행거리", budget: false, range: $draft.mileage)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("옵션").font(AppTypography.sectionTitle)
                            Text("고른 옵션이 모두 있는 매물을 찾아요.").font(AppTypography.detail)
                            Button {
                                editingOptions = true
                            } label: {
                                HStack {
                                    Text("옵션 목록 보기").font(AppTypography.itemTitle)
                                    Spacer()
                                    Text("\(draft.options.count)개 선택").font(AppTypography.detail)
                                    AppIcon.next.tinted(AppColors.textPrimary)
                                }.padding(.horizontal, 12).frame(minHeight: 48)
                                    .background(AppColors.card, in: .rect(cornerRadius: 12))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 12).strokeBorder(
                                            AppColors.borderControl)
                                    }
                            }
                        }
                        PurchaseRangeFields(title: "현금 예산", budget: true, range: $draft.budget)
                    }.padding(.horizontal, 20).padding(.vertical, 8)
                }.scrollDismissesKeyboard(.interactively)
                PurchaseFooter(title: "조건 적용", enabled: valid, rounded: true) { onApply(draft) }
            }
            .font(AppTypography.label).buttonStyle(.plain)
            .foregroundStyle(AppColors.textPrimary)
            .ignoresSafeArea(.container, edges: .bottom)
            .background(AppColors.canvas.ignoresSafeArea())
        }
    }
}

// 같은 범위 입력 UI를 재사용하고, km와 만 원의 검증 규칙만 구분합니다.
private struct PurchaseRangeFields: View {
    let title: String
    let budget: Bool
    @Binding var range: PurchaseRange

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
            HStack(spacing: 16) {
                field("최소", text: $range.minimum)
                field("최대", text: $range.maximum)
            }
            if let reason = range.error(budget: budget) {
                Text(reason).foregroundStyle(AppColors.statusErrorText).font(AppTypography.detail)
            }
        }
    }

    private func field(_ name: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name).font(AppTypography.caption).foregroundStyle(AppColors.textSecondary)
            HStack {
                TextField("제한 없음", text: text)
                    .keyboardType(budget ? .decimalPad : .numberPad)
                    .accessibilityLabel("\(title) \(name)")
                Text(budget ? "만 원" : "km").font(AppTypography.caption)
            }.padding(.horizontal, 12).frame(minHeight: 44)
                .background(AppColors.card, in: .rect(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16).strokeBorder(
                        range.error(budget: budget) == nil
                            ? AppColors.borderControl : AppColors.statusErrorText)
                }
        }
    }
}

struct PurchaseFooter: View {
    let title: String
    var enabled = true
    var rounded = false
    let action: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Button(action: action) {
                Text(title).font(AppTypography.itemTitle)
                    .foregroundStyle(enabled ? AppColors.actionOnPrimary : AppColors.textDisabled)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(
                        enabled ? AppColors.actionPrimary : AppColors.surfaceDisabled,
                        in: .rect(cornerRadius: rounded ? 26 : 12))
            }.buttonStyle(.plain).disabled(!enabled)
        }.padding(.horizontal, 24).padding(.vertical, 16)
    }
}
