// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI

@main struct Postura: App {
  @StateObject var m = Monitor()
  @Environment(\.openWindow) var openWindow
  init() { UserDefaults.standard.register(defaults: ["gain": 1.0, "delay": 20.0]) }
  var body: some Scene {
    Window("Postura 0.19", id: "main") {
      Dashboard(m: m).onAppear {
        m.openMain = { [openWindow] in
          NSApp.activate(ignoringOtherApps: true)
          openWindow(id: "main")
          if let w = NSApp.windows.first(where: {
            $0.identifier?.rawValue == "main" || $0.title == "Postura 0.19"
          }) {
            if w.isMiniaturized { w.deminiaturize(nil) }
            w.makeKeyAndOrderFront(nil)
          }
        }
      }
    }.windowResizability(.contentSize)
    MenuBarExtra {
      Button("Abrir Postura") {
        openWindow(id: "main")
        NSApp.activate(ignoringOtherApps: true)
      }
      Button(m.running ? "Pausar câmera" : "Abrir câmera") { m.toggle() }
      Button("Testar alerta") { m.testNotice() }
      Button("Sair") { NSApp.terminate(nil) }
    } label: {
      Image(nsImage: menuBarBadge(m.score)).renderingMode(.original).accessibilityLabel(
        "Postura " + (m.score.map(String.init) ?? "–"))
    }
  }
}
