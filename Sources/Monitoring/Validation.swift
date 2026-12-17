// SPDX-License-Identifier: GPL-3.0-only
import Foundation

enum SavedValues {
  static func reference(_ values: [Double]?) -> [Double]? {
    guard let values, values.count == 5, values.allSatisfy({ $0.isFinite && abs($0) < 100 }),
      values[0] > 0.09, values[0] <= 1
    else { return nil }
    return values
  }
  static func stats(_ values: [Double]?) -> (Double, Double) {
    guard let values, values.count == 2, values[0] >= 0, values[0] <= values[1], values[1] <= 90000
    else { return (0, 0) }
    return (values[0], values[1])
  }
}

struct Recovery {
  private var attempts = 0
  mutating func retry() -> Bool {
    guard attempts < 2 else { return false }
    attempts += 1
    return true
  }
}
