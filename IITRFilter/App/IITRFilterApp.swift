import SwiftUI

private let appGroup = "group.com.sms-blocker.iitr.filter"

@main
struct IITRFilterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var log: [String] = []

    var body: some View {
        NavigationStack {
            List {
                Section("Enable") {
                    Text("Settings > Messages > Unknown & Spam > Text Message Filter > IITR Message Filter")
                }
                Section("Messages the filter has seen (newest first)") {
                    if log.isEmpty {
                        Text("Nothing yet.")
                    } else {
                        ForEach(log, id: \.self) { entry in
                            Text(entry).font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("IITR Filter")
            .toolbar {
                Button("Refresh", action: load)
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        log = UserDefaults(suiteName: appGroup)?.stringArray(forKey: "log") ?? []
    }
}
