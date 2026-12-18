import SwiftUI
import SceneMessenger

struct ContentView: View {
    @Environment(WindowKeyState.self) private var keyState
    var name: String?

    var body: some View {
        VStack {
            if let name {
                Text("Hello, world! \(name)")
            }  else {
                Text("Hello, world!")
            }
            Text(keyState.isKey ? "This window is key." : "This window is not key.")
                .foregroundStyle(.secondary)
        }
        .fixedSize()
        .padding()
    }
}

#Preview {
    ContentView(name: nil)
        .environment(WindowKeyState())
}
