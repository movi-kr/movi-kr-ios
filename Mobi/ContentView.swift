import SwiftUI
import Playgrounds

struct ContentView: View {
    var body: some View {
        Text("매물 2대")
            .foregroundStyle(AppColors.textPrimary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                AppColors.canvas.ignoresSafeArea()
            }
    }
}

#Preview("MOVI 라이트") {
    ContentView()
        .preferredColorScheme(.light)
}
#Preview("MOVI 다크") {
    ContentView()
        .preferredColorScheme(.dark)

}

#Playground {
    _ = 1 + 2
}
