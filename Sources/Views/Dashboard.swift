// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI

struct Dashboard: View {
  @ObservedObject var m: Monitor
  @AppStorage("gain") var gain = 1.0
  @AppStorage("delay") var delay = 20.0
  @State private var showSettings = false
  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack {
        Text("Postura").font(.largeTitle.bold())
        Spacer()
        Text(m.score.map { "\($0) / 100" } ?? "—").font(.title.monospacedDigit())
          .foregroundStyle(m.gate.elapsed > 0 ? Color.orange : Color.mint)
      }
      ZStack {
        Preview(m: m).frame(width: 480, height: 300).background(.black)
        if !m.running && !m.cameraAllowed {
          Color.black.opacity(0.55)
          Button {
            m.startCamera()
          } label: {
            Label("Permitir câmera", systemImage: "video.fill")
          }
          .buttonStyle(.borderedProminent)
          .controlSize(.large)
          .disabled(m.suspension.reasons.isEmpty == false)
        }
      }
      .clipShape(RoundedRectangle(cornerRadius: 16))
      if m.running && m.base == nil && !m.calibrating {
        VStack(alignment: .leading, spacing: 10) {
          HStack(alignment: .top, spacing: 10) {
            Image(systemName: "scope")
              .font(.title2)
              .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
              Text("Hora de definir sua postura").font(.headline)
              Text(
                "Sem uma postura de referência o Postura não acompanha. Enquadre o rosto e os ombros e inicie a calibração."
              )
              .font(.subheadline)
              .foregroundStyle(.secondary)
              .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
          }
          Button("Iniciar calibração") { m.calibrate(inNotice: false) }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(m.dots.count != 3)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
      }
      Text(m.message)
        .font(m.calibrating ? .title3.weight(.semibold) : .headline)
        .fixedSize(horizontal: false, vertical: true)
      HStack {
        if m.cameraAllowed {
          Button(m.running ? "Pausar câmera" : "Abrir câmera") { m.toggle() }
        }
        if m.base != nil {
          Button("Recalibrar") { m.calibrate(inNotice: false) }
            .disabled(!m.running || m.dots.count != 3 || m.calibrating)
        }
        Spacer()
        Text("Hoje  ·  \(Int(m.total/60)) min  ·  \(Int(100*m.good/max(1,m.total)))% na referência")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      HStack(alignment: .top, spacing: 10) {
        Image(nsImage: menuBarBadge(m.score))
          .resizable()
          .interpolation(.high)
          .frame(width: 48, height: 20)
          .accessibilityHidden(true)
        Text(
          "Pode fechar esta janela: a análise segue pela barra de menus, neste ícone. Ao bloquear o Mac, o acompanhamento da postura é pausado."
        )
        .font(.caption)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
      }
      VStack(alignment: .leading, spacing: 8) {
        Button {
          showSettings.toggle()
        } label: {
          HStack(spacing: 6) {
            Image(systemName: "chevron.right")
              .font(.caption.weight(.semibold))
              .foregroundStyle(.secondary)
              .rotationEffect(.degrees(showSettings ? 90 : 0))
            Text("Configurações")
            Spacer()
          }
          .font(.subheadline)
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        if showSettings {
          VStack(alignment: .leading, spacing: 10) {
            Slider(value: $gain, in: 0.5...2, step: 0.1) {
              Text("Sensibilidade  \(gain, specifier: "%.1f")×")
            }
            Slider(value: $delay, in: 5...60, step: 5) {
              Text("Alertar após \(Int(delay)) s")
            }
          }
        }
      }
    }
    .padding(24)
    .frame(width: 528)
    .onAppear { m.ensureCamera() }
  }
}
