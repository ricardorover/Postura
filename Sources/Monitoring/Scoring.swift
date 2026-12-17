// SPDX-License-Identifier: GPL-3.0-only
import Foundation

struct Reading {
  var values: [Double]
  var points: [CGPoint]
  var usingShoulders = false
  func compare(_ base: [Double], _ gain: Double) -> (Int, String) {
    let v = values
    guard let base = SavedValues.reference(base), v.count == 5, v.allSatisfy({ $0.isFinite }) else {
      return (0, "Recalibre a postura")
    }
    let gain = gain.isFinite ? min(2, max(0.5, gain)) : 1
    var errors = [
      (v[0] / base[0] - 1) / 0.20, (base[1] - v[1]) / base[0] / 0.34,
      abs(v[2] - base[2]) / 0.21, abs(v[3] - base[3]) / 0.18,
      (base[4] - v[4]) / 0.28,
    ].map { max(0, $0) * gain }
    if points.count == 1 && !usingShoulders { errors.removeLast(2) }
    let i = errors.indices.max { errors[$0] < errors[$1] }!
    let penalty = 35 * errors[i] + 8 * (errors.reduce(0, +) - errors[i])
    let score = penalty.isFinite ? 100 - Int(min(100, penalty)) : 0
    return (
      score,
      [
        "Rosto mais perto da tela", "Cabeça mais baixa", "Cabeça inclinada", "Ombros inclinados",
        "Rosto mais perto dos ombros",
      ][i]
    )
  }
}

struct TrackingMemory {
  var seen = -Double.infinity
  var full = -Double.infinity
  var shoulders = [Double]()
  func holding(_ now: Double) -> Bool { now - seen < 1.8 }
  mutating func estimate(_ r: Reading, _ base: [Double], _ now: Double) -> Reading {
    seen = now
    if r.points.count == 3 {
      full = now
      shoulders = Array(r.values.suffix(2))
      return r
    }
    let weight = min(1, max(0, (1.8 - (now - full)) / 0.8))
    guard weight > 0, shoulders.count == 2 else { return r }
    var result = r
    for i in 0..<2 { result.values[i + 3] = base[i + 3] + weight * (shoulders[i] - base[i + 3]) }
    // Retain shoulder contributions without drawing stale markers.
    result.usingShoulders = true
    return result
  }
}

struct TimerGate {
  var greenUntil = 0.0
  var green: Bool { greenUntil > 0 }
  mutating func expire(_ now: Double) {
    if now >= greenUntil { greenUntil = 0 }
  }
  var elapsed = 0.0
  var alert = false
  mutating func step(
    _ score: Int?, _ dt: Double, _ limit: Double, now: Double = ProcessInfo.processInfo.systemUptime
  ) {
    guard let s = score, dt <= 1.6 else {
      self = TimerGate()
      return
    }
    expire(now)
    if s < 65 {
      if green {
        greenUntil = 0
        elapsed = limit
      }
      elapsed += dt
      alert = elapsed >= limit
    } else if s >= 75 {
      if alert { greenUntil = now + 2 }
      alert = false
      elapsed = 0
    } else if !alert {
      elapsed = 0
    }
  }
}

func band(_ score: Int?) -> Int {
  guard let s = score else { return 0 }
  return s >= 75 ? 3 : s >= 65 ? 2 : 1
}
