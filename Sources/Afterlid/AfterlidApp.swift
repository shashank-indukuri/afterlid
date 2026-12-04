import AfterlidCore
import AppKit
import SwiftUI

@main
struct AfterlidApp: App {
    @State private var model = AppModel()

    init() {
        SignalCleanup.install()
    }

    var body: some Scene {
        MenuBarExtra {
            MenuView(model: model)
        } label: {
            Image(nsImage: MenuBarIcon.image(model.icon))
        }
    }
}

struct MenuView: View {
    let model: AppModel

    var body: some View {
        Text(model.status)
        Divider()
        Picker("Keep awake", selection: Binding(get: { model.mode }, set: model.select(mode:))) {
            Text("Off").tag(Mode.off)
            Text("Always").tag(Mode.always)
            Text("While agents work").tag(Mode.agents)
        }
        .pickerStyle(.inline)
        Picker("Turn off after", selection: Binding(get: { model.duration }, set: model.select(duration:))) {
            ForEach(Duration.allCases) { Text($0.label).tag($0) }
        }
        Divider()
        if !model.lidClosedModeReady {
            Button("Enable Lid-Closed Mode…") { model.enableLidClosedMode() }
        }
        Toggle("Open at Login", isOn: Binding(get: { model.opensAtLogin }, set: model.setOpensAtLogin))
        Button("Show Log") { model.openLog() }
        Button("Quit Afterlid") { model.quit() }
            .keyboardShortcut("q")
    }
}
