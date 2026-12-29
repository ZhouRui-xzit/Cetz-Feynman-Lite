#import "../lib.typ": diagram-data, render
#import "../src/annotations.typ": momentum-data, auto-label-position, head-points
#import "../src/paths.typ": frame, sub, mul
#import "../examples/data/multiloop.typ": cases
#import "../examples/data/momentum-loops.typ": with-momenta, momentum-unit
#set text(font: "Libertinus Serif", size: 10pt)
#set page(width: auto, height: auto, margin: 5mm)

// The entire shaft and both arrowhead tips must clear the measured label.
// Reversing momentum does not reverse the side chosen by edge orientation.
#let check-position(r, unit) = {
  let m = momentum-data(r)
  let fixed = momentum-data((..r, momentum: (..r.momentum, label-offset: 0.20)))
  assert(fixed.points == m.points and fixed.direction == m.direction)
  let c = auto-label-position(r, m, unit)
  let size = measure(text(top-edge: "bounds", bottom-edge: "bounds", m.label))
  let n = frame(r.table, r.momentum.at).normal
  if r.momentum.side == "right" { n = mul(n, -1) }
  let half = (calc.abs(n.first())*size.width + calc.abs(n.last())*size.height)/2
  for p in m.points + head-points(m.tip, m.direction) {
    let d = sub(c, p)
    let dist = (d.first()*n.first()+d.last()*n.last())*unit
    assert(dist >= half + 1.24pt, message: "momentum label too close to arrow on " + r.id)
  }
}
#context {
  let count = 0
  for c in cases {
    let d = diagram-data(..with-momenta(c))
    let marks = d.routes.filter(r => r.momentum != none)
    assert(marks.len() == c.loops)
    count += marks.len()
    // A connected complement with V-1 edges proves independence of the chords.
    let tree = d.edges.filter(e => e.momentum == none)
    assert(tree.len() == d.vertices.len()-1)
    let reached = (d.vertices.first().id,)
    let i = 0
    while i < reached.len() {
      let v = reached.at(i)
      for e in tree.filter(e => e.from == v or e.to == v) {
        for id in (e.from, e.to) { if not reached.contains(id) { reached.push(id) } }
      }
      i += 1
    }
    assert(reached.len() == d.vertices.len(), message: "dependent loop momenta in " + c.id)
    for r in marks { check-position(r, momentum-unit(c)) }
  }
  assert(count == 46)
  for side in ("left", "right") {
    for direction in ("forward", "backward") {
      let m = (label: $p_1+k_2$, direction: direction, side: side, label-offset: auto)
      for bend in (0, 0.6, -0.5) {
        let r = diagram-data(("a", "b", (particle: "photon", momentum: m, bend: bend))).routes.first()
        for unit in (4mm, 10mm) { check-position(r, unit) }
      }
    }
  }
}
Automatic label spacing and 46 independent loop momenta passed.
#parbreak()
#render(diagram-data(("a", "b", (momentum: (label-offset: auto),))))
