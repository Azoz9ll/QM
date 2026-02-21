import SwiftUI

@main
struct QMApp: App {
    var body: some Scene {
        WindowGroup {
            LoginViewControllerWrapper()
        }
    }
}

// أزلنا أي تعريف إضافي لـ ContentView من هنا لتجنب التعارض.
