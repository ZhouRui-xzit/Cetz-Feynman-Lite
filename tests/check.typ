#import "../lib.typ": diagram-data, styles, register-style
#import "../src/paths.typ": frame, distance
#import "../src/annotations.typ": arrow-data, momentum-data
#let near(a, b) = assert(distance(a, b) < 0.00001, message: repr((a, b)))
#let vs = ((id: "z", at: (0, 0), marker: "none"), (id: "a", at: (4, 0), marker: "none"))
#let data(..options) = diagram-data(vertices: vs, edges: ((id: "e", from: "z", to: "a", ..options.named()),))
#let r = data(particle: "fermion", momentum: (label: $p$,)).routes.first()
#near(frame(r.table, 0).point, (0, 0))
#near(frame(r.table, 1).point, (4, 0))
#near(arrow-data(r).direction, (1, 0))
#let m = momentum-data(r)
#near(m.points.first(), (1.4, 0.25))
#near(m.points.last(), (2.6, 0.25))
#near(m.direction, (1, 0))
#near(m.label-position, (2, 0.45))
#for side in ("left", "right") {
  for direction in ("forward", "backward") {
    let baseline = momentum-data(data(momentum: (side: side, direction: direction)).routes.first())
    for gap in (0, 0.35) {
      let changed = momentum-data(data(momentum: (side: side, direction: direction, label-offset: gap)).routes.first())
      assert(changed.points == baseline.points)
      near(changed.label-position, (2, (0.25 + gap)*(if side == "left" {1} else {-1})))
    }
  }
}
#let backward = data(particle: "fermion", arrow: "backward", momentum: (direction: "forward", side: "right",)).routes.first()
#near(arrow-data(backward).direction, (-1, 0))
#near(momentum-data(backward).direction, (1, 0))
#near(momentum-data(backward).points.first(), (1.4, -0.25))
#let reversed-momentum = data(particle: "fermion", momentum: (direction: "backward",)).routes.first()
#near(arrow-data(reversed-momentum).direction, (1, 0))
#near(momentum-data(reversed-momentum).direction, (-1, 0))
// Renaming IDs cannot reverse arrow semantics, including curved paths.
#for bend in (0, -0.65, 0.65) {
  let original = data(particle: "fermion", bend: bend).routes.first()
  let renamed = diagram-data(vertices: ((id: "a", at: (0, 0), marker: "none"), (id: "z", at: (4, 0), marker: "none")),
    edges: ((from: "a", to: "z", particle: "fermion", bend: bend),)).routes.first()
  near(arrow-data(original).direction, arrow-data(renamed).direction)
  near(frame(original.table, 0).point, (0, 0))
  near(frame(original.table, 1).point, (4, 0))
}
#let reverse-edge = diagram-data(vertices: vs, edges: ((from: "a", to: "z", particle: "fermion", momentum: (:)),)).routes.first()
#near(arrow-data(reverse-edge).direction, (-1, 0))
#near(momentum-data(reverse-edge).points.first(), (2.6, -0.25))
// Tuple and dictionary declarations normalize identically.
#assert(diagram-data(vertices: vs, edges: (("z", "a", (id: "e")),)) == data())
#let registry = register-style(styles, "custom", (line: "double", arrow: "backward", paint: blue))
#let custom = diagram-data(vertices: vs, registry: registry, edges: (("z", "a", (particle: "custom", style: (paint: red), arrow: "forward")),)).routes.first()
#assert(custom.style.line == "double" and custom.style.paint == red and custom.arrow == "forward")
#for particle in styles.keys() { assert(data(particle: particle).routes.first().style.line == styles.at(particle).line) }
// Finite circular vertices trim the path to their boundaries; none does not.
#for marker in ("none", "dot", "cross", "circle", "blob") {
  let route = diagram-data(vertices: vs.map(v => (..v, marker: marker, size: 0.3)), edges: (("z", "a"),)).routes.first()
  let radius = if ("dot", "circle", "blob").contains(marker) {0.3} else {0}
  assert(calc.abs(distance(frame(route.table, route.start).point, (0, 0))-radius) < 0.00001)
  assert(calc.abs(distance(frame(route.table, route.end).point, (4, 0))-radius) < 0.00001)
}
// Arc-length mapping differs from raw cubic parameterization.
#let cubic = data(controls: ((0.1, 2), (0.2, 2))).routes.first()
#near(frame(cubic.table, 0).point, (0, 0))
#near(frame(cubic.table, 1).point, (4, 0))
#let steps = range(20).map(i => distance(frame(cubic.table, i/20).point, frame(cubic.table, (i+1)/20).point))
#assert(calc.max(..steps)/calc.min(..steps) < 1.1)
#let parallel = diagram-data(vertices: vs, edges: ((id: "b", from: "z", to: "a"), (id: "a", from: "a", to: "z")))
#let shuffled = diagram-data(vertices: vs.rev(), edges: parallel.edges.rev())
#for route in parallel.routes { assert(route.path == shuffled.routes.find(e => e.id == route.id).path) }
#assert(parallel.routes.map(e => frame(e.table, 0.5).point).dedup().len() == 2)
#let loops = diagram-data(vertices: ((id: "v", at: (0, 0)),), edges: range(3).map(i => (id: str(i), from: "v", to: "v", particle: "fermion", momentum: (side: "right",))))
#assert(loops.routes.map(e => e.path.angle).dedup().len() == 3)
#for route in loops.routes {
  near(frame(route.table, 0).point, (0, 0))
  near(frame(route.table, 1).point, (0, 0))
  assert(route.start > 0 and route.end < 1)
  assert(momentum-data(route).points.len() == 33)
}
#assert(diagram-data(("i", "v"), ("v", "o"), incoming: ("i",), outgoing: ("o",)).routes.len() == 2)
All model, registry, boundary, direction, and arc-length assertions passed.
