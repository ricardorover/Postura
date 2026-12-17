// SPDX-License-Identifier: GPL-3.0-only
import Foundation

struct Suspension {
  enum Action { case pause, resume, none }
  var reasons = Set<String>()
  var resume = false
  mutating func transition(_ key: String, _ pause: Bool, _ running: Bool) -> Action {
    if pause {
      reasons.insert(key)
      if running {
        resume = true
        return .pause
      }
    } else if reasons.remove(key) != nil && reasons.isEmpty && resume {
      resume = false
      return .resume
    }
    return .none
  }
}
