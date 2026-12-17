// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI

struct Notice: View {
  @ObservedObject var m: Monitor
  var body: some View {
    VStack(spacing: 8) {
      HStack {
        Image(
          systemName: m.calibrating
            ? "scope" : (m.gate.green ? "checkmark.circle.fill" : "exclamationmark.triangle.fill"))
        Text(
          m.calibrating
            ? "Calibrando…"
            : (m.gate.green
              ? "Postura ajustada" : (m.demo ? "Teste de alerta" : "Ajuste a postura"))
        ).bold()
        Spacer()
        Text(m.score.map { String($0) } ?? "–").font(.title2.bold().monospacedDigit())
      }.font(.title3).padding(.horizontal, 16)
      Text(m.message).font(.callout.weight(.medium)).lineLimit(1).minimumScaleFactor(0.75)
      Preview(m: m).frame(width: 264, height: 144).background(.black).clipShape(
        RoundedRectangle(cornerRadius: 10))
      Color.clear.frame(height: 30)
    }.foregroundStyle(.black).frame(width: 300, height: 266)
      .background(
        m.gate.green
          ? Color(red: 0.30, green: 0.86, blue: 0.49) : Color(red: 1, green: 0.51, blue: 0.09),
        in: RoundedRectangle(cornerRadius: 18)
      )
      .overlay {
        Button {
          m.openMain?()
        } label: {
          Color.clear.contentShape(Rectangle()).frame(width: 300, height: 266)
        }.buttonStyle(.plain).accessibilityLabel("Abrir Postura")
      }
      .overlay(alignment: .bottom) {
        HStack(spacing: 14) {
          if !m.calibrating {
            Button {
              m.calibrate(inNotice: true)
            } label: {
              Label("Recalibrar", systemImage: "scope")
                .font(.caption.bold()).foregroundStyle(.black)
                .padding(.horizontal, 9).frame(height: 26)
                .background(.white.opacity(0.55), in: Capsule())
                .contentShape(Capsule())
            }.buttonStyle(.plain).disabled(!m.running)
              .help("Salvar uma nova referência após 5 segundos")
          }
          Button {
            m.dismissNotice()
          } label: {
            Text(m.calibrating ? "Cancelar" : "Dispensar").bold().foregroundStyle(.white)
              .padding(.horizontal, 18).frame(height: 30).background(.black, in: Capsule())
          }.buttonStyle(.plain)
        }.padding(.bottom, 10)
      }

  }
}
