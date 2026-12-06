import SwiftUI

// @main은 앱을 실행할 때 Swift가 이 타입에서 시작하도록 지정합니다.
@main struct MyApp: App {
    // Scene은 앱 창의 구성을 뜻합니다. 창 안에서 그려지는 개별 화면은 View입니다.
    var body: some Scene {
        // WindowGroup은 앱의 창을 만들고 그 안에 첫 화면을 표시합니다.
        WindowGroup {
            MainTabsView()
        }
    }
}
