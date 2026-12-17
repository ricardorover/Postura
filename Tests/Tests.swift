// SPDX-License-Identifier: GPL-3.0-only
import CoreGraphics
import Foundation

@main enum Tests {
  static func main() {
    let base = [0.3, 0.6, 0, 0, 0.9]
    var r = Reading(values: base, points: [.zero, .zero, .zero])
    var partial = Reading(values: [0.3, 0.6, 0, 0, 0], points: [.zero])
    precondition(partial.compare(base, 1).0 == 100)
    partial.values[0] = 0.39
    precondition(partial.compare(base, 1).0 < 65)
    var tilted = r
    tilted.values[3] = 0.3
    precondition(tilted.compare(base, 1).0 < 65)
    precondition(r.compare(base, 1).0 == 100)
    r.values[0] = 0.39
    precondition(r.compare(base, 1).0 < 65)
    var g = TimerGate()
    for _ in 1...39 { g.step(40, 0.5, 20) }
    precondition(!g.alert)
    g.step(40, 0.5, 20)
    precondition(g.alert)
    g.step(80, 0.5, 20, now: 10)
    precondition(!g.alert && g.green)
    g.step(80, 0.2, 20, now: 11.9)
    precondition(g.green)
    g.step(80, 0.1, 20, now: 12)
    precondition(!g.green)
    var mem = TrackingMemory()
    _ = mem.estimate(tilted, base, 0)
    precondition(mem.holding(1.5) && !mem.holding(1.9))
    partial.values[0] = base[0]
    precondition(mem.estimate(partial, base, 0.5).compare(base, 1).0 == tilted.compare(base, 1).0)
    precondition(mem.estimate(partial, base, 1.4).compare(base, 1).0 < 100)
    precondition(mem.estimate(partial, base, 2).compare(base, 1).0 == 100)
    g.step(30, 1, 1)
    g.step(nil, 1, 1)
    precondition(!g.alert)
    g.step(30, 1, 1)
    g.step(30, 5, 1)
    precondition(!g.alert)
    precondition([nil, 64, 65, 74, 75, 100].map(band) == [0, 1, 2, 2, 3, 3])
    var lock = Suspension()
    precondition(lock.transition("lock", true, true) == .pause)
    precondition(lock.transition("display", true, false) == .none)
    precondition(lock.transition("display", false, false) == .none)
    precondition(lock.transition("lock", false, false) == .resume)
    precondition(lock.transition("lock", true, false) == .none)
    precondition(lock.transition("lock", false, false) == .none)

    precondition(SavedValues.reference(base) == base)
    for invalid in [[], [0.1], [0, 0, 0, 0, 0], [0.5, 0, 0, .nan, 0], [0.5, 0, 0, 0, .infinity]]
      as [[Double]]
    {
      precondition(SavedValues.reference(invalid) == nil)
    }
    precondition(SavedValues.stats([2, 4]) == (2, 4))
    precondition(SavedValues.stats([2]) == (0, 0))
    precondition(SavedValues.stats([3, 2]) == (0, 0))
    var recovery = Recovery()
    precondition(recovery.retry())
    precondition(recovery.retry())
    precondition(!recovery.retry())
    print("Postura tests passed")
  }
}
