import SwiftUI
import Playgrounds

struct ContentView: View {
    // body는 화면에 어떤 뷰를 표시할지 정의합니다.
    var body: some View {
        // 샘플 결과 수에 디자인 시스템의 글자 스타일과 색상을 적용합니다.
        Text("매물 2대")
            .font(AppTypography.resultCount)
            .foregroundStyle(AppColors.textPrimary)
            // 텍스트를 담는 영역을 화면에 맞게 늘립니다. 글자 크기는 font가 결정합니다.
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                // 배경만 화면 가장자리까지 확장해 상태 표시줄 뒤도 같은 색으로 채웁니다.
                AppColors.canvas.ignoresSafeArea()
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
