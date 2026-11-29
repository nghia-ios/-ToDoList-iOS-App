import SwiftUI
import FirebaseCore
import FirebaseAuth

@main
struct ToDoListApp: App {

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
