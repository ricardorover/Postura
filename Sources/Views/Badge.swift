// SPDX-License-Identifier: GPL-3.0-only
import SwiftUI

func menuBarBadge(_ score: Int?) -> NSImage {
  let color = [NSColor.lightGray, .systemRed, .systemYellow, .systemGreen][band(score)]
  let image = NSImage(size: NSSize(width: 48, height: 20), flipped: false) { rect in
    let path = NSBezierPath(roundedRect: rect.insetBy(dx: 0, dy: 1), xRadius: 6, yRadius: 6)
    NSColor(white: 0.09, alpha: 0.88).setFill()
    path.fill()
    let symbol =
      NSImage(systemSymbolName: "figure.seated.side", accessibilityDescription: nil)
      ?? NSImage(systemSymbolName: "chair.fill", accessibilityDescription: nil)
    let config = NSImage.SymbolConfiguration(paletteColors: [color])
    symbol?.withSymbolConfiguration(config)?.draw(in: NSRect(x: 3, y: 2, width: 16, height: 16))
    func centered(_ text: String, _ font: NSFont, _ y: CGFloat, _ height: CGFloat) {
      let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.white]
      let size = text.size(withAttributes: attrs)
      text.draw(
        at: NSPoint(x: 34 - size.width / 2, y: y + (height - size.height) / 2),
        withAttributes: attrs)
    }
    centered(
      score.map(String.init) ?? "–", .monospacedDigitSystemFont(ofSize: 12, weight: .bold), 0, 20)
    return true
  }
  image.isTemplate = false
  return image
}
