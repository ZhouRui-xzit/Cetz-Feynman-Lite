#import "../src/feynman.typ": diagram-data
#import "../src/geometry.typ": point, tangent, wave
#import "../src/sqed-cases.typ": cases
#let close(a, b) = calc.abs(a.at(0) - b.at(0)) < 0.00001 and calc.abs(a.at(1) - b.at(1)) < 0.00001
#assert(cases.len() == 14)
#for c in cases {
  let r = diagram-data(..c.connections, incoming: c.incoming, outgoing: c.outgoing, theory: "scalar-qed")
  assert(r.loops == c.loops, message: c.name + ": wrong loop count")
  assert(r.routes.len() == c.connections.len())
  let internal = r.routes.filter(e => r.interactions.contains(e.from) and r.interactions.contains(e.to))
  assert(internal.len() - r.interactions.len() + 1 == c.loops)
  assert(r == diagram-data(..c.connections, incoming: c.incoming, outgoing: c.outgoing, theory: "scalar-qed"))
  let reordered = diagram-data(..c.connections.rev(), incoming: c.incoming, outgoing: c.outgoing, theory: "scalar-qed")
  assert(r.positions == reordered.positions and r.loops == reordered.loops)
  for id in r.interactions {
    let scalars = r.routes.filter(e => e.particle == "scalar")
    assert(scalars.filter(e => e.from == id).len() == 1)
    assert(scalars.filter(e => e.to == id).len() == 1)
  }
  for e in r.routes {
    let p = e.path
    let pair = (e.from, e.to).sorted()
    assert(close(point(p, 0), r.positions.at(pair.first())), message: c.name + ": start")
    assert(close(point(p, 1), r.positions.at(pair.last())), message: c.name + ": end")
    if e.particle == "photon" {
      let pts = wave(p)
      assert(not e.arrow)
      assert(close(pts.first(), point(p, 0)) and close(pts.last(), point(p, 1)))
      assert(pts.any(pt => not close(pt, pts.first())))
    } else { assert(e.arrow) }
  }
}
// Photon order cannot change charge flow or geometry. Scalar reversal is tested as invalid separately.
#let c = cases.at(4)
#let reversed = c.connections.map(e => {
  if e.len() == 3 and e.at(2).at("particle", default: "scalar") == "photon" {
    (e.at(1), e.at(0), e.at(2))
  } else {e}
})
#let original = diagram-data(..c.connections, incoming: c.incoming, outgoing: c.outgoing, theory: "scalar-qed")
#let flipped = diagram-data(..reversed, incoming: c.incoming, outgoing: c.outgoing, theory: "scalar-qed")
#assert(original.routes.map(e => e.path) == flipped.routes.map(e => e.path))
All 14 scalar QED topology and geometry cases passed.
