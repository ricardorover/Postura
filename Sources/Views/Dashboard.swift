// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI

struct Dashboard: View {
  @ObservedObject var m: Monitor
  @AppStorage("gain") var gain = 1.0
  @AppStorage("delay") var delay = 20.0
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text("Postura").font(.largeTitle.bold())
        Spacer()
        Text(m.score.map { "\($0) / 100" } ?? "—").font(.title.monospacedDigit())
          .foregroundStyle(m.gate.elapsed > 0 ? Color.orange : Color.mint)
      }
      Preview(m: m).frame(width: 480, height: 300).background(.black).clipShape(
        RoundedRectangle(cornerRadius: 16))
      Text(m.message).font(.headline)
      HStack {
        Button(m.running ? "Pausar" : "Iniciar câmera") { m.toggle() }.buttonStyle(
          .borderedProminent)
        Button(m.base == nil ? "Calibrar" : "Recalibrar") { m.calibrate(inNotice: false) }
          .disabled(m.dots.count != 3 || m.calibrating)
        Spacer()
        Text("Hoje  ·  \(Int(m.total/60)) min  ·  \(Int(100*m.good/max(1,m.total)))% na referência")
          .font(.caption)
      }
      Divider()
      Slider(value: $gain, in: 0.5...2, step: 0.1) {
        Text("Sensibilidade  \(gain,specifier:"%.1f")×")
      }
      Slider(value: $delay, in: 5...60, step: 5) { Text("Alertar após \(Int(delay)) s") }
    }.padding(24).frame(width: 528)
  }
}
