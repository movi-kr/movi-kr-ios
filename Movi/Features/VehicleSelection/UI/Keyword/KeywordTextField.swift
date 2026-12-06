import SwiftUI

#if canImport(UIKit)
import UIKit

// UIKit의 markedTextRange로 한글 입력기가 아직 글자를 조합하는지 확인합니다.
struct KeywordTextField: UIViewRepresentable {
    // 검색어와 초점 상태는 부모 뷰가 소유합니다. UIKit 입력란은 Binding으로 이 값을 읽고 씁니다.
    @Binding var text: String
    @Binding var focusRequested: Bool
    @Binding var isFocused: Bool
    let onEdit: (Bool) -> Void
    let onSubmit: () -> Void

    // SwiftUI가 이 입력란을 처음 만들 때 한 번 호출합니다. 키보드와 UIKit 이벤트 연결을 여기서 설정합니다.
    func makeUIView(context: Context) -> FocusableTextField {
        let field = FocusableTextField()
        field.delegate = context.coordinator
        field.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .editingChanged)
        field.returnKeyType = .search
        field.enablesReturnKeyAutomatically = true
        field.autocorrectionType = .no
        field.autocapitalizationType = .none
        field.accessibilityLabel = "검색어"
        field.accessibilityIdentifier = "vehicle-search-keyword"
        field.adjustsFontForContentSizeCategory = true
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    // SwiftUI 상태가 바뀔 때 이미 만들어 둔 입력란에 새 텍스트, 색상, 초점 요청을 반영합니다.
    func updateUIView(_ field: FocusableTextField, context: Context) {
        context.coordinator.view = self
        if field.text != text {
            field.text = text
        }
        let baseFont = UIFont(name: "PretendardVariable-Regular", size: 15) ?? .systemFont(ofSize: 15)
        let font = UIFontMetrics(forTextStyle: .body).scaledFont(for: baseFont)
        field.font = font
        field.textColor = UIColor(AppColors.textPrimary)
        field.attributedPlaceholder = NSAttributedString(
            string: "검색어를 입력해 주세요",
            attributes: [.font: font, .foregroundColor: UIColor(AppColors.textSecondary)]
        )
        field.setFocusRequested(focusRequested)
    }

    // Coordinator는 UIKit의 이벤트를 받아 SwiftUI 쪽 콜백과 Binding으로 전달합니다.
    func makeCoordinator() -> Coordinator { Coordinator(view: self) }

    final class FocusableTextField: UITextField {
        private var focusRequested = false

        func setFocusRequested(_ requested: Bool) {
            guard focusRequested != requested else { return }
            focusRequested = requested
            if requested {
                focusAfterAttachment()
            } else if isFirstResponder, markedTextRange == nil {
                resignFirstResponder()
            }
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            focusAfterAttachment()
        }

        private func focusAfterAttachment() {
            // 화면이 전환되는 동안에는 UITextField가 아직 윈도우에 없을 수 있습니다.
            // 연결 후 다음 실행 차례에 최신 요청을 확인하고 키보드 입력을 받습니다.
            guard focusRequested, window != nil else { return }
            DispatchQueue.main.async { [weak self] in
                guard let self, self.focusRequested, self.window != nil, !self.isFirstResponder else { return }
                self.becomeFirstResponder()
            }
        }
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var view: KeywordTextField

        init(view: KeywordTextField) { self.view = view }

        // 타이핑할 때마다 최신 내용을 공유합니다. markedTextRange가 있으면 입력기에서 아직 글자를 조합 중입니다.
        @objc func changed(_ field: UITextField) {
            view.text = field.text ?? ""
            view.onEdit(field.markedTextRange != nil)
        }

        func textFieldDidBeginEditing(_ textField: UITextField) {
            // UIKit이 SwiftUI의 뷰 갱신 중에 콜백을 호출할 수 있어 다음 MainActor 차례로 넘깁니다.
            Task { @MainActor in
                guard textField.window != nil, textField.isFirstResponder else { return }
                view.focusRequested = true
                view.isFocused = true
            }
        }

        func textFieldDidEndEditing(_ textField: UITextField) {
            Task { @MainActor in
                guard !textField.isFirstResponder else { return }
                view.focusRequested = false
                view.isFocused = false
            }
        }

        // 키보드 검색 키를 누르면 확정된 입력만 넘깁니다. false를 반환해 UIKit 기본 처리 대신 이 화면의 흐름을 사용합니다.
        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            if textField.markedTextRange == nil { view.onSubmit() }
            return false
        }
    }
}
// UIKit을 사용할 수 없는 플랫폼은 SwiftUI TextField로 입력을 받습니다.
#else
struct KeywordTextField: View {
    @Binding var text: String
    @Binding var focusRequested: Bool
    @Binding var isFocused: Bool
    let onEdit: (Bool) -> Void
    let onSubmit: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        TextField("검색어를 입력해 주세요", text: $text)
            .textFieldStyle(.plain)
            .font(AppTypography.body)
            .focused($focused)
            .onChange(of: text) { onEdit(false) }
            .onChange(of: focusRequested) { _, requested in focused = requested }
            .onChange(of: focused) { _, value in
                focusRequested = value
                isFocused = value
            }
            .onSubmit(onSubmit)
    }
}
#endif
