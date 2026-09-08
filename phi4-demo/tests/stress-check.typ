#import "../src/feynman.typ": diagram-data
#import "../src/geometry.typ": point, wave
#import "../src/ordering.typ": crossing-count
#import "../src/routing.typ": crossing-display, split-at-crossings, distance, sample, route-hits
#import "../src/stress-cases.typ": cases
#let close(a, b) = calc.abs(a.at(0) - b.at(0)) < 0.00001 and calc.abs(a.at(1) - b.at(1)) < 0.00001
#let distance-to-segment(p, a, b) = {
  let dx = b.at(0) - a.at(0)
  let dy = b.at(1) - a.at(1)
  let d2 = dx*dx + dy*dy
  let t = if d2 < 0.00000001 {0} else {
    calc.max(0, calc.min(1, ((p.at(0) - a.at(0))*dx + (p.at(1) - a.at(1))*dy) / d2))
  }
  calc.sqrt(calc.pow(p.at(0) - a.at(0) - t*dx, 2) + calc.pow(p.at(1) - a.at(1) - t*dy, 2))
}
#let metrics = ()
#for (index, c) in cases.enumerate() {
  let r = diagram-data(..c.connections, incoming: c.incoming, outgoing: c.outgoing, theory: "scalar-qed")
  assert(r.loops == c.loops, message: c.name)
  assert(r.routes.len() == c.connections.len())
  assert(r.circular-crossings == (0, 0, 0, 0, 0, 0, 1, 1, 3).at(index))
  assert(r.crossings.len() == if index == 8 {1} else {0}, message: c.name + ": routed crossings")
  assert(r.rerouted.len() == if index >= 6 {1} else {0})
  if index >= 6 {
    // Higher-resolution independent resampling catches coarse-routing false positives/negatives.
    let count = 0
    for (i, a) in r.routes.enumerate() {
      for b in r.routes.slice(i + 1) {
        count += route-hits(a, b, sample(a.path, n: 80), sample(b.path, n: 80), r.positions).len()
      }
    }
    assert(count == r.crossings.len())
  }
  let links = r.routes.filter(e => r.interactions.contains(e.from) and r.interactions.contains(e.to))
  let old-score(id) = {
    let n = 0
    for e in c.connections {
      if e.at(0) == id or e.at(1) == id {
        for endpoint in e.slice(0, 2) {
          if c.incoming.contains(endpoint) { n -= 1 }
          if c.outgoing.contains(endpoint) { n += 1 }
        }
      }
    }
    n
  }
  let before = crossing-count(r.interactions.sorted(key: id => (old-score(id), id)), links)
  assert(r.circular-crossings <= before)
  for e in r.routes {
    let ids = (e.from, e.to).sorted()
    assert(close(point(e.path, 0), r.positions.at(ids.first())))
    assert(close(point(e.path, 1), r.positions.at(ids.last())))
    let pts = if e.particle == "photon" {wave(e.path)} else {range(81).map(i => point(e.path, i/80))}
    for id in r.positions.keys().filter(id => id != e.from and id != e.to) {
      for i in range(pts.len() - 1) {
        assert(distance-to-segment(r.positions.at(id), pts.at(i), pts.at(i+1)) > 0.1,
          message: c.name + ": route touches unrelated vertex " + id)
      }
    }
  }
  // Renaming must not restore avoidable chord crossings; orientation may change.
  let all-ids = r.positions.keys().sorted()
  for shift in (1, 3) {
    let rename(id) = "n" + str(100 + calc.rem(all-ids.position(x => x == id) + shift, all-ids.len()))
    let edges = c.connections.rev().map(e => (rename(e.at(0)), rename(e.at(1)), ..e.slice(2)))
    let renamed = diagram-data(..edges, incoming: c.incoming.map(rename), outgoing: c.outgoing.map(rename), theory: "scalar-qed")
    assert(renamed.loops == r.loops and renamed.circular-crossings == r.circular-crossings)
  }
  if r.crossings.len() > 0 {
    let display = crossing-display(r)
    assert(display.centers.len() > 0)
    for (j, centers) in display.gaps.enumerate() {
      if centers.len() == 0 { continue }
      let chunks = split-at-crossings(display.paths.at(j), centers)
      assert(chunks.len() >= 2)
      assert(close(chunks.first().first(), display.paths.at(j).first()))
      assert(close(chunks.last().last(), display.paths.at(j).last()))
      for chunk in chunks {
        for i in range(chunk.len() - 1) {
          assert(centers.all(p => distance-to-segment(p, chunk.at(i), chunk.at(i+1)) >= 0.139))
        }
      }
    }
  }
  metrics.push((name: c.name, loops: r.loops, before: before, after: r.circular-crossings,
    routed: r.crossings.len(), rerouted: r.rerouted))
}
// Explicit bend overrides are constraints, even when they leave crossings.
#let locked = cases.at(6)
#let locked-edges = locked.connections.map(e => {
  if e.len() == 3 { (e.at(0), e.at(1), (..e.at(2), bend: 0)) } else {e}
})
#let locked-result = diagram-data(..locked-edges, incoming: (), outgoing: (), theory: "scalar-qed")
#assert(locked-result.rerouted == ())
#assert(locked-result.crossings.len() == 1)
#assert(locked-result.routes.filter(e => e.particle == "photon").all(e => e.path.kind == "line"))
#metadata(metrics) <stress-results>
Nine stress cases passed: topology, endpoints, sampled vertex clearance, and renamed/reordered crossing counts.
