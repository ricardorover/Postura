import AVFoundation
// SPDX-License-Identifier: GPL-3.0-only
import CoreImage
import Vision

// Session control, detection state and sample callbacks run on the same serial queue.
// The main actor attaches preview layers and installs the delivery closure before start.
final class Camera: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
  let session = AVCaptureSession()
  private let queue = DispatchQueue(label: "camera")
  private var last = 0.0
  private let deliver: @Sendable (CGSize?, Reading?) -> Void
  init(deliver: @escaping @Sendable (CGSize?, Reading?) -> Void) {
    self.deliver = deliver
    super.init()
  }
  func restart() {
    queue.async { [self] in
      session.stopRunning()
      for output in session.outputs { session.removeOutput(output) }
      for input in session.inputs { session.removeInput(input) }
    }
    run(true)
  }
  func run(_ on: Bool) {
    queue.async { [self] in
      if !on {
        session.stopRunning()
        return
      }
      if session.outputs.isEmpty {
        guard
          let device = AVCaptureDevice.default(
            .builtInWideAngleCamera, for: .video, position: .unspecified)
            ?? AVCaptureDevice.default(for: .video),
          let input = try? AVCaptureDeviceInput(device: device)
        else {
          deliver(nil, nil)
          return
        }
        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: queue)
        if session.canSetSessionPreset(.vga640x480) { session.sessionPreset = .vga640x480 }
        guard session.canAddInput(input) else {
          deliver(nil, nil)
          return
        }
        session.addInput(input)
        guard session.canAddOutput(output) else {
          session.removeInput(input)
          deliver(nil, nil)
          return
        }
        session.addOutput(output)
      }
      session.startRunning()
      if !session.isRunning { deliver(nil, nil) }
    }
  }
  func captureOutput(
    _ output: AVCaptureOutput, didOutput buffer: CMSampleBuffer,
    from connection: AVCaptureConnection
  ) {
    let now = ProcessInfo.processInfo.systemUptime
    guard now - last >= 0.145, let pixel = CMSampleBufferGetImageBuffer(buffer) else { return }
    last = now
    let ci = CIImage(cvPixelBuffer: pixel)
    let body = VNDetectHumanBodyPoseRequest()
    let face = VNDetectFaceRectanglesRequest()
    try? VNImageRequestHandler(cvPixelBuffer: pixel, orientation: .up).perform([face, body])
    func measure() -> Reading? {
      guard face.results?.count == 1, let f = face.results?.first, f.boundingBox.height > 0.09
      else { return nil }
      let box = f.boundingBox
      let center = CGPoint(x: box.midX, y: box.midY)
      guard
        let pose = body.results?.first, let p = try? pose.recognizedPoints(.all),
        let a = p[.leftShoulder], let b = p[.rightShoulder], min(a.confidence, b.confidence) > 0.35,
        abs(a.x - b.x) > 0.12, min(a.x, b.x) < box.midX, max(a.x, b.x) > box.midX,
        max(a.y, b.y) < box.midY
      else {
        return Reading(
          values: [box.height, box.midY, f.roll?.doubleValue ?? 0, 0, 0], points: [center])
      }
      let slope = (a.y - b.y) / (a.x - b.x) * ci.extent.height / ci.extent.width
      return Reading(
        values: [
          box.height, box.midY, f.roll?.doubleValue ?? 0, slope,
          (box.midY - (a.y + b.y) / 2) / box.height,
        ],
        points: [a.location, b.location, CGPoint(x: box.midX, y: box.midY)])
    }
    let reading = measure()
    deliver(ci.extent.size, reading)
  }
}
