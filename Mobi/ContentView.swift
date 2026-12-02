import SwiftUI
import Playgrounds

struct ContentView: View {
    // body는 화면에 어떤 뷰를 표시할지 정의합니다.
    var body: some View {
        // 샘플 결과 수에 디자인 시스템의 글자 스타일과 색상을 적용합니다.
        ListingFilterButton {
            print("조건 버튼을 눌렀어요.")
        }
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
