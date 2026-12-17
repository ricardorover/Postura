import AVFoundation
// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI

struct Live: NSViewRepresentable {
  let session: AVCaptureSession
  func makeNSView(context: Context) -> NSView {
    let v = NSView()
    let layer = AVCaptureVideoPreviewLayer(session: session)
    layer.videoGravity = .resizeAspect
    if let c = layer.connection, c.isVideoMirroringSupported {
      c.automaticallyAdjustsVideoMirroring = false
      c.isVideoMirrored = false
    }
    v.layer = layer
    v.wantsLayer = true
    return v
  }
  func updateNSView(_ view: NSView, context: Context) {}
}

struct Preview: View {
  @ObservedObject var m: Monitor
  var body: some View {
    if let frame = m.frame {
      Live(session: m.camera.session).aspectRatio(frame.width / frame.height, contentMode: .fit)
        .overlay {
          GeometryReader { geo in
            ForEach(m.dots.indices, id: \.self) { i in
              Circle().fill(.mint).frame(width: 10, height: 10)
                .position(x: m.dots[i].x * geo.size.width, y: (1 - m.dots[i].y) * geo.size.height)
            }
          }
        }.scaleEffect(x: -1, y: 1)
    } else {
      Image(systemName: "video.slash").font(.largeTitle).foregroundStyle(.secondary)
    }
  }
}
