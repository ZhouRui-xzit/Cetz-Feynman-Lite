// Physics checks belong to the fixtures, not to the general drawing library.
#import "../examples/data/multiloop.typ": cases, topology, f, g, p, s, h
#import "../lib.typ" as lib
#import "../src/strokes.typ": stroke-points
#import "../src/paths.typ": distance
#import "../src/layout.typ": hits
#import "../src/geometry.typ": point
#import "../src/crossings.typ": crossing-parts
#set page(width: auto, height: auto, margin: 5mm)
#let checked(c, args) = {
  let d = lib.diagram-data(..args)
  let reverse = lib.diagram-data(..(..args, edges: args.edges.rev()))
  assert(d.positions == reverse.positions, message: c.id + " positions changed on reversal")
  let seen = (d.vertices.first().id,)
  let i = 0
  while i < seen.len() {
    let id = seen.at(i)
    for e in d.edges.filter(e => e.from == id or e.to == id) {
      for w in (e.from, e.to) { if w not in seen {seen.push(w)} }
    }
    i += 1
  }
  let loops = d.edges.len()-d.vertices.len()+1
  assert(seen.len() == d.vertices.len() and loops == c.loops, message: c.id + " wrong topology")
  for v in d.vertices {
    let into = d.edges.filter(e => e.to == v.id).map(e => e.particle)
    let out = d.edges.filter(e => e.from == v.id).map(e => e.particle)
    let fields = (into+out).sorted()
    let valid = if v.role != "interaction" { fields.len() == 1 }
      else if c.theory == "phi4" { fields == (s,)*4 }
      else if c.theory == "QED" { fields == (f, f, p) }
      else if c.theory == "Yukawa" { fields == (f, f, s) }
      else if c.theory == "QCD" { ((f, f, g), (h, h, g), (g,)*3, (g,)*4).contains(fields) }
    assert(valid, message: c.id + " invalid vertex " + v.id + repr(fields))
    if v.role == "interaction" {
      for a in (f, h) {
        assert(into.filter(x => x == a).len() == out.filter(x => x == a).len(), message: c.id + " flow violation")
      }
    }
  }
  let sample = (:)
  for r in d.routes {
    let other = reverse.routes.find(edge => edge.id == r.id)
    assert(other.path == r.path, message: c.id + " routing changed on reversal")
    assert(hits(r.path, r, d.vertices, d.positions).len() == 0, message: c.id + " edge through a vertex")
    let pts = stroke-points(r)
    sample.insert(r.id, pts)
    for (id, pt) in ((r.from, pts.first()), (r.to, pts.last())) {
      let vertex = d.vertices.find(v => v.id == id)
      let radius = if vertex.marker == "dot" {vertex.size} else {0}
      assert(calc.abs(distance(pt, d.positions.at(id))-radius) < 0.00001, message: c.id + " wrong endpoint")
    }
  }
  let parts = crossing-parts(d, sample, gap: c.gap)
  let cuts = parts.values().map(a => a.len()-1).sum()
  let expected = (E2: 1, E5: 3, B2: 1).at(c.id, default: 0)
  assert(cuts == expected, message: c.id + " wrong number of gaps")
  d
}

#for c in cases {
  let reference = checked(c, c.args)
  let d = checked(c, topology(c))
  // The declared main lines are a test oracle, never passed to the layout engine.
  let lines = c.args.at("layout", default: (:)).at("main-lines", default: ())
  if c.id == "G2" { lines = (("i", "a", "b", "c", "o"),) }
  for line in lines {
    let ps = line.map(id => d.positions.at(id))
    assert(ps.map(p => p.last()).dedup().len() == 1, message: c.id + " main line not horizontal")
    let xs = ps.map(p => p.first())
    assert(xs == xs.sorted() and xs.len() == xs.dedup().len())
    for r in d.routes.filter(r => r.particle == f and line.contains(r.from)) { assert(r.path.kind == "line") }
  }
  if lines.len() == 2 { assert(d.positions == reference.positions) }
  if c.id in ("E1", "E6", "Y1") {
    let ys = d.routes.filter(r => r.particle != f).map(r => point(r.path, 0.5).last())
    assert(ys == ys.sorted().rev() and ys.dedup().len() == ys.len() and ys.last() > 0)
  }
  if c.id == "G1" {
    let ys = d.routes.filter(r => r.particle == g).map(r => point(r.path, 0.5).last())
    assert(ys.first()*ys.last() < 0)
  }
  if c.id == "E3" {
    assert(d.positions.c.first() < d.positions.d.first() and d.positions.c.last() > d.positions.a.last())
  }
  if c.id in ("E4", "G3", "G5", "G6") {
    assert(d.positions.i.last() == d.positions.o.last())
    assert(d.positions.i.first() < d.positions.a.first())
    if c.id in ("G5", "G6") {
      assert(d.positions == reference.positions)
      assert(d.routes.all(r => r.path.kind == "line"))
    } else {
      assert(d.positions.b.first() == d.positions.d.first())
      assert(d.positions.b.last() > 0 and d.positions.d.last() < 0)
    }
  }
  [#c.id #std.h(2mm) #c.loops loops #std.h(2mm) reference + automatic passed #linebreak()]
}
