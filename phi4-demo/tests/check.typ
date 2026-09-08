#import "../src/layout.typ": layout
#import "../src/examples.typ": cases
#for (i, item) in cases.enumerate() {
  let g = item.at(1)
  let r = layout(g.vertices, g.edges)
  assert(r.loops == (0, 1, 1, 2).at(i))
  assert(r.positions.len() == g.vertices.len())
  assert(r.routes.len() == g.edges.len())
  assert(r == layout(g.vertices, g.edges))
  assert(r == layout(g.vertices.rev(), g.edges.rev()))
  for e in r.routes {
    let a = r.positions.at(e.from)
    let b = r.positions.at(e.to)
    let p = e.path
    if p.kind == "loop" {
      assert(p.origin == a and a == b)
      assert(p.size > 0 and p.aspect > 0)
    } else {
      assert((p.points.first() == a and p.points.last() == b) or
        (p.points.first() == b and p.points.last() == a))
      if p.kind == "arc" {
        let first = p.points.first()
        let last = p.points.last()
        let end = (first.at(0) + p.radius * (calc.cos(p.start + p.delta) - calc.cos(p.start)),
          first.at(1) + p.radius * (calc.sin(p.start + p.delta) - calc.sin(p.start)))
        assert(calc.abs(end.at(0) - last.at(0)) < 0.00001, message: repr((p, end, last)))
        assert(calc.abs(end.at(1) - last.at(1)) < 0.00001)
      }
    }
  }
  let internal = r.routes.filter(e => r.interactions.contains(e.from) and r.interactions.contains(e.to))
  assert(internal.map(e => e.path).dedup().len() == internal.len())
}
All positive acceptance assertions passed.

#import "../src/examples.typ": sunset, tadpole, edge
#let sr = layout(sunset.vertices, sunset.edges)
#assert(sr.routes.filter(e => e.path.kind == "arc").all(e => calc.abs(e.path.delta) == 180deg and e.path.radius == 1.4))
#for bend in (-1, -0.5, 0, 0.5, 1) {
  let g = sunset
  g.edges = g.edges.map(e => { if e.id == "p1" { e.bend = bend }; e })
  let r = layout(g.vertices, g.edges)
  assert(r == layout(g.vertices.rev(), g.edges.rev()))
  let reversed = layout(g.vertices, g.edges.map(e => { let a = e.from; e.from = e.to; e.to = a; e }))
  assert(r.positions == reversed.positions)
  assert(r.routes.map(e => e.path) == reversed.routes.map(e => e.path))
  let p = r.routes.find(e => e.id == "p1").path
  assert(p.kind == if bend == 0 {"line"} else {"arc"})
  if bend != 0 {
    let a = p.points.first()
    let b = p.points.last()
    assert(calc.abs(a.at(0) + p.radius * (calc.cos(p.start + p.delta) - calc.cos(p.start)) - b.at(0)) < 0.00001)
    assert(calc.abs(a.at(1) + p.radius * (calc.sin(p.start + p.delta) - calc.sin(p.start)) - b.at(1)) < 0.00001)
  }
}
#let g = tadpole
#(g.edges.at(2) = edge("p", "v", "v", loop-size: 0.8, loop-aspect: 0.65, loop-angle: 65deg))
#let lp = layout(g.vertices, g.edges).routes.find(e => e.id == "p").path
#assert(lp.size == 0.8 and lp.aspect == 0.65 and lp.angle == 65deg)
