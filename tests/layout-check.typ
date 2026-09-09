#import "../lib.typ": diagram-data
#import "../src/layout.typ": hits
#import "../src/paths.typ": distance
#import "../src/geometry.typ": point
#let clear(data) = {
  for e in data.routes { assert(hits(e.path, e, data.vertices, data.positions).len() == 0) }
}
// Names deliberately disagree with connectivity order.
#let chain = diagram-data(("a", "z"), ("z", "b"), ("b", "c"))
#assert(chain.positions.a.at(0) < chain.positions.z.at(0) and chain.positions.z.at(0) < chain.positions.b.at(0))
#clear(chain)
#let oriented = diagram-data(("i", "z"), ("z", "a"), ("a", "o"), incoming: ("i",), outgoing: ("o",))
#assert(oriented.positions.z.at(0) < oriented.positions.a.at(0))
#assert(oriented.routes.all(e => e.path.kind == "line"))
#for n in (3, 4, 6) {
  let edges = range(n).map(i => (id: "e"+str(i), from: str(i), to: str(calc.rem(i+1, n))))
  let ring = diagram-data(edges: edges)
  clear(ring)
  assert(ring.positions.values().map(p => p.at(1)).dedup().len() > 1)
  let lengths = ring.routes.map(r => distance(r.path.points.first(), r.path.points.last()))
  assert(calc.max(..lengths)-calc.min(..lengths) < 0.00001)
  assert(ring.positions == diagram-data(edges: edges.rev()).positions)
  let multiple = diagram-data(edges: edges+((id: "extra", from: "0", to: "1"), (id: "loop", from: "0", to: "0")))
  assert(multiple.positions == ring.positions)
  clear(multiple)
}
// External fans stay local to their actual attachment vertex.
#let legs = diagram-data(("a", "b"), ("b", "c"), ("c", "a"),
  ("i1", "a"), ("i2", "a"), ("c", "o1"), ("c", "o2"),
  incoming: ("i1", "i2"), outgoing: ("o1", "o2"))
#assert(legs.positions.i1.at(0) == legs.positions.a.at(0)-2.8)
#assert(legs.positions.o1.at(0) == legs.positions.c.at(0)+2.8)
#assert(legs.positions.i1.at(1) != legs.positions.i2.at(1))
#clear(legs)
// Fixed positions survive; automatic paths bend around a third vertex.
#let fixed = ((id: "a", at: (0, 0)), (id: "b", at: (2, 0)), (id: "c", at: (4, 0)))
#let bypass = diagram-data(vertices: fixed, edges: (("a", "b"), ("b", "c"), ("a", "c")))
#for v in fixed { assert(bypass.positions.at(v.id) == v.at) }
#assert(bypass.routes.last().path.kind == "arc")
#clear(bypass)
#let partial = diagram-data(vertices: ((id: "a", at: (10, 4)), (id: "b"), (id: "c")), edges: (("a", "b"), ("b", "c"), ("c", "a")))
#assert(partial.positions.a == (10, 4))
#clear(partial)
// A pinned endpoint occupies the other vertex's default template position.
#let reserved = diagram-data(vertices: ((id: "a"), (id: "b", at: (0, 0))), edges: (("a", "b"),))
#assert(reserved.positions.b == (0, 0) and reserved.positions.a != (0, 0))
#clear(reserved)
#let moved = diagram-data(vertices: ((id: "a"), (id: "b", at: (2.8, 0)),
  (id: "obstacle", at: (0, 0)), (id: "i", role: "incoming")), edges: (("a", "b"), ("i", "a")))
#assert(moved.positions.a != (0, 0))
#assert(moved.positions.i.at(1) == moved.positions.a.at(1))
#clear(moved)
// Automatic loop orientation also avoids unrelated vertices.
#let loop = diagram-data(vertices: ((id: "a", at: (0, 0)), (id: "b", at: (0, 1.3))), edges: (("a", "a"),))
#assert(loop.routes.first().path.angle != 90deg)
#clear(loop)
// Unsupported branching and disconnected components still receive safe paths.
#clear(diagram-data(("a", "b"), ("a", "c"), ("a", "d")))
#clear(diagram-data(("a", "b"), ("c", "d")))
// Repairs of parallel edges must not collapse onto the same alternative.
#let parallel = diagram-data(vertices: fixed, edges: (("a", "c", (id: "one")), ("a", "c", (id: "two")), ("a", "c", (id: "three"))))
#clear(parallel)
#assert(parallel.routes.map(e => e.path).dedup().len() == 3)
// Explicit bend reserves its physical side even if its ID sorts last or the
// edge is declared backwards. Check geometric separation, not dictionary form.
#let endpoints = ((id: "a", at: (0, 0), marker: "none"), (id: "b", at: (4, 0), marker: "none"))
#let separated(data) = {
  for (i, e) in data.routes.enumerate() {
    for other in data.routes.slice(i+1) {
      assert(distance(point(e.path, 0.5), point(other.path, 0.5)) > 0.05)
    }
  }
}
#for reverse in (false, true) {
  for manual-id in ("a", "z") {
    let edges = (
      (id: manual-id, from: if reverse {"b"} else {"a"}, to: if reverse {"a"} else {"b"}, bend: if reverse {-0.3} else {0.3}),
      (id: "b", from: "a", to: "b", particle: "fermion"),
    )
    let result = diagram-data(vertices: endpoints, edges: edges)
    separated(result)
    let manual = result.routes.find(e => e.id == manual-id)
    assert(distance(point(manual.path, 0.5), (2, 0.6)) < 0.00001)
    let reordered = diagram-data(vertices: endpoints.rev(), edges: edges.rev())
    for e in result.routes { assert(e.path == reordered.routes.find(r => r.id == e.id).path) }
  }
}
// Multiple fixed slots, including a straight cubic, remain unchanged.
#let mixed-edges = (
  (id: "z1", from: "a", to: "b", bend: -0.6),
  (id: "z2", from: "b", to: "a", bend: -0.6),
  (id: "z3", from: "a", to: "b", controls: ((1, 0), (3, 0))),
  (id: "a1", from: "a", to: "b"), (id: "a2", from: "b", to: "a"), (id: "a3", from: "a", to: "b"),
)
#let mixed = diagram-data(vertices: endpoints, edges: mixed-edges)
#separated(mixed)
#for e in mixed.routes.filter(e => e.id.starts-with("z")) {
  let alone = diagram-data(vertices: endpoints, edges: (mixed-edges.find(r => r.id == e.id),))
  assert(e.path == alone.routes.first().path)
}
#let shuffled-mixed = diagram-data(vertices: endpoints, edges: mixed-edges.rev())
#for e in mixed.routes { assert(e.path == shuffled-mixed.routes.find(r => r.id == e.id).path) }
// Explicitly coincident paths remain the user's choice.
#let intentional = diagram-data(vertices: endpoints, edges: (("a", "b", (bend: 0.3)), ("a", "b", (bend: 0.3))))
#assert(intentional.routes.first().path == intentional.routes.last().path)
// Collision repair must also respect a manual sibling's occupied arc.
#let rerouted = diagram-data(vertices: fixed, edges: (("a", "c", (id: "z", bend: 0.2)), ("a", "c", (id: "a")), ("a", "c", (id: "b"))))
#clear(rerouted)
#separated(rerouted)
// The same reservation rule applies to explicit and automatic self-loops.
#let mixed-loops = diagram-data(vertices: ((id: "v", at: (0, 0)),), edges: (
  (id: "z", from: "v", to: "v", loop-angle: 90deg), (id: "a", from: "v", to: "v"),
))
#separated(mixed-loops)
#assert(mixed-loops.routes.find(e => e.id == "z").path.angle == 90deg)
// Coordinate-free scattering: both vertices have incoming and outgoing legs.
// They need separate rows, not successive time columns.
#let scattering-edges = (
  (id: "e1", from: "e-in", to: "v-e", particle: "fermion"),
  (id: "e2", from: "v-e", to: "e-out", particle: "fermion"),
  (id: "m1", from: "mu-in", to: "v-mu", particle: "fermion"),
  (id: "m2", from: "v-mu", to: "mu-out", particle: "fermion"),
  (id: "exchange", from: "v-e", to: "v-mu", particle: "photon"),
)
#let scattering-vertices = (
  (id: "e-in", role: "incoming"), (id: "e-out", role: "outgoing"),
  (id: "mu-in", role: "incoming"), (id: "mu-out", role: "outgoing"),
  (id: "v-e"), (id: "v-mu"),
)
#let scattering = diagram-data(vertices: scattering-vertices, edges: scattering-edges)
#let scattering-shape(data, pairs) = {
  let xs = pairs.map(pair => data.positions.at(pair.at(1)).at(0))
  assert(calc.max(..xs)-calc.min(..xs) < 0.00001)
  let ys = pairs.map(pair => data.positions.at(pair.at(1)).at(1))
  assert(ys.dedup().len() == pairs.len())
  for (incoming, vertex, outgoing) in pairs {
    let a = data.positions.at(incoming)
    let v = data.positions.at(vertex)
    let b = data.positions.at(outgoing)
    assert(a.at(0) < v.at(0) and v.at(0) < b.at(0))
    assert(a.at(1) == v.at(1) and b.at(1) == v.at(1))
  }
  assert(data.routes.all(e => e.path.kind == "line"))
  clear(data)
}
#let pairs = (("e-in", "v-e", "e-out"), ("mu-in", "v-mu", "mu-out"))
#scattering-shape(scattering, pairs)
#let inferred = diagram-data(edges: scattering-edges, incoming: ("e-in", "mu-in"), outgoing: ("e-out", "mu-out"))
#assert(inferred.positions == scattering.positions)
#let reversed-scattering = diagram-data(vertices: scattering-vertices.rev(), edges: scattering-edges.rev().map(e => (..e, from: e.to, to: e.from)))
#assert(reversed-scattering.positions == scattering.positions)
// Arbitrary renaming may swap rows, but must retain the scattering structure.
#let rename(id) = if id == "v-e" {"z9"} else if id == "v-mu" {"a1"} else {id}
#let renamed-scattering = diagram-data(vertices: scattering-vertices.map(v => (..v, id: rename(v.id))),
  edges: scattering-edges.map(e => (..e, from: rename(e.from), to: rename(e.to))))
#scattering-shape(renamed-scattering, pairs.map(pair => pair.map(rename)))
// Explicit placements still override the role-aware template.
#let pinned-scattering = diagram-data(vertices: scattering-vertices.map(v => if v.id == "v-e" {(..v, at: (10, 5))} else {v}), edges: scattering-edges)
#assert(pinned-scattering.positions.at("v-e") == (10, 5))
#scattering-shape(pinned-scattering, pairs)
#let fixed-scattering = diagram-data(vertices: scattering-vertices.map(v => if v.id == "v-e" {(..v, at: (-2, 0))} else if v.id == "v-mu" {(..v, at: (2, 0))} else {v}), edges: scattering-edges)
#assert(fixed-scattering.positions.at("v-e") == (-2, 0) and fixed-scattering.positions.at("v-mu") == (2, 0))
// The rule extends to a chain of three exchange vertices, independently of
// particle presets; it is not special-cased to the names in examples/qed.typ.
#let rows = range(3).map(i => ("in"+str(i), "v"+str(i), "out"+str(i)))
#let row-vertices = rows.map(p => ((id: p.at(0), role: "incoming"), (id: p.at(1)), (id: p.at(2), role: "outgoing"))).flatten()
#let row-edges = rows.map(p => ((from: p.at(0), to: p.at(1)), (from: p.at(1), to: p.at(2)))).flatten() + (("v0", "v1"), ("v1", "v2"))
#scattering-shape(diagram-data(vertices: row-vertices, edges: row-edges), rows)
// Annihilation has incoming legs at one vertex and outgoing at the other.
// Preserve its horizontal exchange, even with the same internal topology.
#let annihilation = diagram-data(vertices: scattering-vertices.map(v => if v.id == "e-out" {(..v, role: "incoming")} else if v.id == "mu-in" {(..v, role: "outgoing")} else {v}), edges: scattering-edges)
#assert(annihilation.positions.at("v-e").at(0) < annihilation.positions.at("v-mu").at(0))
#assert(annihilation.positions.at("v-e").at(1) == annihilation.positions.at("v-mu").at(1))
#clear(annihilation)
Topology layout and non-endpoint collision checks passed.
