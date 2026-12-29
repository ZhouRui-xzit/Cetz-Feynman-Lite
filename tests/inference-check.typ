#import "../lib.typ": diagram-data
#import "../examples/data/multiloop.typ": cases, topology, ladder
#let fixture(id) = topology(cases.find(c => c.id == id))
#let old(args) = diagram-data(..args, layout: (infer: false))
#let fallback(args) = {
  let d = diagram-data(..args)
  let basic = old(args)
  assert(d.positions == basic.positions)
  assert(d.routes.map(e => e.path) == basic.routes.map(e => e.path))
}

// Walk a reversed antifermion chain from the incoming leg. IDs and arrow
// orientation must not decide which edge of a parallel pair is straight.
#let nested = fixture("E6")
#let flipped = nested.edges.rev().map(e => (..e, from: e.to, to: e.from, arrow: "backward"))
#let reverse = diagram-data(..(..nested, edges: flipped))
#assert(reverse.positions == diagram-data(..nested).positions)
#assert(reverse.routes.all(r => r.arrow == "backward"))
#assert(reverse.routes.filter(r => r.particle == "fermion").all(r => r.path.kind == "line"))
#assert(reverse.positions != old(nested).positions)
#let boxed = fixture("B2")
#assert(diagram-data(..boxed).positions == diagram-data(edges: boxed.edges.rev(),
  incoming: boxed.incoming.rev(), outgoing: boxed.outgoing.rev()).positions)

// Neither a degree-three branch in the fermion subgraph nor a missing
// rung may be silently guessed. A standalone loop is not an open chain.
#fallback((..nested, edges: nested.edges.map(e =>
  if e.id == "bridge0" {(..e, particle: "fermion")} else {e})))
#let gl = fixture("G6")
#fallback((..gl, edges: gl.edges.filter(e => e.from != "t2" or e.to != "u2")))
#fallback(fixture("S3"))
#let pinned = ((id: "i", role: "incoming"), (id: "o", role: "outgoing"),
  ..range(8).map(i => (id: "v" + str(i), at: if i == 3 {(1, 4)} else {auto})))
#fallback((edges: nested.edges, vertices: pinned))
#fallback((..nested, edges: nested.edges.map(e => if e.id == "bridge0" {(..e, bend: 0.4)} else {e})))
#let manual = (main-lines: (("i", "v0", "v1", "v2", "v3", "v4", "v5", "v6", "v7", "o"),))
#assert(diagram-data(..nested, layout: manual).positions ==
  diagram-data(..nested, layout: (..manual, infer: false)).positions)

// Strip all coordinates and rename vertices to interleave their lexical order.
// Swapping top and bottom is harmless. Each rung must still be vertical.
#for n in range(2, 8) {
  let raw = ladder(n)
  let ids = raw.vertices.map(v => v.id)
  let name(v) = "node-" + str(calc.rem(7*ids.position(x => x == v), 101))
  let edges = raw.edges.rev().map(e => (..e, from: name(e.to), to: name(e.from)))
  let d = diagram-data(edges: edges, incoming: (name("i"),), outgoing: (name("o"),))
  let pos(id) = d.positions.at(name(id))
  let x = pos("a").first()
  for i in range(1, n) {
    let t = pos("t"+str(i))
    let u = pos("u"+str(i))
    assert(t.first() == u.first() and t.last()*u.last() < 0 and t.first() > x)
    x = t.first()
  }
  assert(pos("b").first() > x and pos("o").first() > pos("b").first())
}

// Four-leg all-boson ladder, including a reversed rung.
#let bosons = fixture("B1")
#let box = diagram-data(..(..bosons, edges: bosons.edges.map(e =>
  if e.from == "b" and e.to == "e" {(..e, from: "e", to: "b", particle: "gluon")}
  else {(..e, particle: "gluon")})))
#assert(box.positions.a.last() == box.positions.c.last() and box.positions.d.last() == box.positions.f.last())
#assert(box.positions.a.first() < box.positions.b.first() and box.positions.b.first() < box.positions.c.first())
#assert(box.positions.b.first() == box.positions.e.first() and box.positions.b.last() != box.positions.e.last())
Automatic main lines, capped and open ladders, fallbacks and user overrides passed.
