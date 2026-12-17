import AVFoundation
// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI

@MainActor final class Monitor: ObservableObject {
  lazy var camera = Camera { [weak self] image, reading in
    DispatchQueue.main.async { [weak self] in self?.update(image, reading) }
  }
  var suspension = Suspension()
  func event(_ reason: String, _ pause: Bool) {
    switch suspension.transition(reason, pause, running) {
    case .pause: toggle()
    case .resume: toggle()
    case .none: break
    }
  }
  func observeScreen() {
    let dist = DistributedNotificationCenter.default()
    let ws = NSWorkspace.shared.notificationCenter
    for (reason, off, on) in [
      ("lock", "com.apple.screenIsLocked", "com.apple.screenIsUnlocked"),
      (
        "display", NSWorkspace.screensDidSleepNotification.rawValue,
        NSWorkspace.screensDidWakeNotification.rawValue
      ),
      (
        "system", NSWorkspace.willSleepNotification.rawValue,
        NSWorkspace.didWakeNotification.rawValue
      ),
      (
        "session", NSWorkspace.sessionDidResignActiveNotification.rawValue,
        NSWorkspace.sessionDidBecomeActiveNotification.rawValue
      ),
    ] {
      let center: NotificationCenter = reason == "lock" ? dist : ws
      for (name, pause) in [(off, true), (on, false)] {
        _ = center.addObserver(forName: Notification.Name(name), object: nil, queue: .main) {
          [weak self] _ in
          MainActor.assumeIsolated { self?.event(reason, pause) }
        }
      }
    }
  }
  @Published var running = false
  @Published private(set) var cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
  @Published var frame: CGSize?
  @Published var dots: [CGPoint] = []
  @Published var message = "Permita o acesso à câmera para começar."
  @Published var score: Int?
  var cameraAllowed: Bool { cameraStatus == .authorized }
  @Published var calibrating = false
  var memory = TrackingMemory()
  var openMain: (() -> Void)?
  @Published var gate = TimerGate()
  @Published var good = 0.0
  @Published var total = 0.0
  var base = SavedValues.reference(UserDefaults.standard.array(forKey: "base") as? [Double])
  var samples = [[Double]]()
  var last = 0.0, start = 0.0
  var panel: NSPanel?
  var watchdog: Timer?
  var recovery = Recovery()
  private var requesting = false
  var day: String { "day." + Date.now.formatted(date: .numeric, time: .omitted) }
  var key = ""
  func loadDay() {
    key = day
    (good, total) = SavedValues.stats(UserDefaults.standard.array(forKey: key) as? [Double])
  }
  init() {
    for (key, range, fallback) in [("gain", 0.5...2.0, 1.0), ("delay", 5.0...60.0, 20.0)] {
      let prefs = UserDefaults.standard
      if let stored = prefs.object(forKey: key) {
        if let value = stored as? Double, range.contains(value) { continue }
        prefs.set(fallback, forKey: key)
      }
    }
    loadDay()
    observeScreen()
    watchdog = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
      MainActor.assumeIsolated { self?.checkVideo() }
    }
  }
  private func checkVideo() {
    let now = ProcessInfo.processInfo.systemUptime
    guard running, now - last > 4 else { return }
    reset()
    frame = nil
    guard recovery.retry() else {
      toggle()
      message = "Sem vídeo. Verifique a câmera e inicie novamente."
      return
    }
    last = now
    message = "Reconectando câmera…"
    camera.restart()
  }
  private var fromNotice = false
  func calibrate(inNotice: Bool) {
    guard running, !calibrating else { return }
    demo = false
    fromNotice = inNotice
    calibrating = true
    reset()
    message = "Enquadre o rosto e os dois ombros. Depois mantenha a postura que quer como referência."
  }
  func dismissNotice() {
    if fromNotice {
      calibrating = false
      fromNotice = false
      samples = []
      message = "Calibração cancelada"
    }
    demo = false
    gate = TimerGate()
    panel?.orderOut(nil)
  }
  func reset() {
    memory = TrackingMemory()
    score = nil
    gate = TimerGate()
    samples = []
    dots = []
    if !calibrating { fromNotice = false }
    if !fromNotice { panel?.orderOut(nil) }
  }
  func refreshCameraStatus() {
    cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
  }
  func ensureCamera() {
    guard !running else { return }
    startCamera()
  }
  func toggle() {
    if running { pauseCamera() } else { startCamera() }
  }
  func pauseCamera() {
    guard running else { return }
    running = false
    calibrating = false
    reset()
    frame = nil
    camera.run(false)
    message = "Câmera pausada"
  }
  func startCamera() {
    guard !running, !requesting, suspension.reasons.isEmpty else { return }
    requesting = true
    Task {
      let ok = await AVCaptureDevice.requestAccess(for: .video)
      self.refreshCameraStatus()
      self.requesting = false
      guard self.suspension.reasons.isEmpty else { return }
      guard ok else {
        self.message =
          "Permita o acesso em Ajustes do Sistema → Privacidade e Segurança → Câmera."
        return
      }
      self.recovery = Recovery()
      self.running = true
      self.last = ProcessInfo.processInfo.systemUptime
      self.message = "Iniciando câmera…"
      self.camera.run(true)
    }
  }
  func update(_ image: CGSize?, _ reading: Reading?) {
    guard running else { return }
    guard let image else {
      message = "Câmera indisponível"
      return
    }
    recovery = Recovery()
    frame = image
    let now = ProcessInfo.processInfo.systemUptime
    let dt = now - last
    last = now
    if dt > 1.6 { reset() }
    guard let r = reading else {
      if !calibrating && score != nil && memory.holding(now) {
        dots = []
        gate.expire(now)
        if !gate.alert && !gate.green && !demo { panel?.orderOut(nil) }
        return
      }
      reset()
      message =
        base == nil || calibrating
        ? "Para calibrar, deixe um rosto e os dois ombros bem visíveis na câmera."
        : "Enquadre um rosto e os dois ombros."
      return
    }
    dots = r.points
    if dots.count == 1 && (calibrating || base == nil) {
      samples = []
      message = "Ainda falta enquadrar os dois ombros para calibrar."
      return
    }
    if calibrating {
      if samples.isEmpty { start = now }
      samples.append(r.values)
      let left = max(0, Int(ceil(5 - now + start)))
      message =
        left == 0
        ? "Salvando sua postura de referência…"
        : "Mantenha essa postura confortável — salvando a referência em \(left) s"
      if now - start >= 5 && samples.count >= 5 {
        let measured = (0..<5).map { i in samples.map { $0[i] }.sorted()[samples.count / 2] }
        guard let valid = SavedValues.reference(measured) else {
          samples = []
          message = "Não deu para medir. Afaste ou aproxime um pouco e tente de novo."
          return
        }
        base = valid
        UserDefaults.standard.set(valid, forKey: "base")
        if fromNotice { gate.greenUntil = now + 2 }
        fromNotice = false
        calibrating = false
        samples = []
        message = "Referência salva. O Postura vai comparar com essa postura."
      }
      return
    }
    guard let base else {
      message = "Enquadramento ok. Inicie a calibração e segure uma postura confortável por 5 s."
      return
    }
    let prefs = UserDefaults.standard
    let (s, reason) = memory.estimate(r, base, now).compare(base, prefs.double(forKey: "gain"))
    score = s
    gate.step(s, dt, prefs.double(forKey: "delay"))
    message = s >= 75 ? "Próximo da referência" : reason
    if dots.count == 1 { message += " · Só rosto" }
    if day != key { loadDay() }
    if dt <= 1.6 {
      total += dt
      if s >= 75 { good += dt }
      if Int(total) != Int(total - dt) { prefs.set([good, total], forKey: key) }
    }
    if gate.alert || gate.green { showNotice() } else if !demo { panel?.orderOut(nil) }
  }
  @Published var demo = false
  func testNotice() {
    demo = true
    showNotice()
    DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [weak self] in
      guard let self else { return }
      demo = false
      if !gate.alert && !gate.green && !fromNotice { panel?.orderOut(nil) }
    }
  }
  func showNotice() {
    if panel == nil {
      let p = NSPanel(
        contentRect: NSRect(x: 0, y: 0, width: 300, height: 266),
        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
      p.isOpaque = false
      p.backgroundColor = .clear
      p.hasShadow = true
      p.level = .floating
      p.hidesOnDeactivate = false
      p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
      p.isMovableByWindowBackground = false
      p.contentView = NSHostingView(rootView: Notice(m: self))
      if let f = NSScreen.main?.visibleFrame {
        p.setFrameTopLeftPoint(NSPoint(x: f.maxX - 320, y: f.maxY - 20))
      }
      panel = p
    }
    if panel?.isVisible == false { panel?.orderFrontRegardless() }

  }
}
