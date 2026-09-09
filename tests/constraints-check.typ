#import "../lib.typ": diagram-data
#import "../src/geometry.typ": point
#import "../src/layout.typ": hits
#import "../examples/data/qed-constrained.typ": constrained
#for case in constrained {
  let data = diagram-data(edges: case.edges, incoming: case.incoming, outgoing: case.outgoing, layout: case.layout)
  for line in case.layout.main-lines {
    let y = data.positions.at(line.first()).at(1)
    for id in line { assert(calc.abs(data.positions.at(id).at(1)-y) < 0.00001) }
    for i in range(line.len()-1) { assert(data.positions.at(line.at(i)).at(0) < data.positions.at(line.at(i+1)).at(0)) }
  }
  for order in (case.layout.incoming-order, case.layout.outgoing-order) {
    for i in range(order.len()-1) { assert(data.positions.at(order.at(i)).at(1) > data.positions.at(order.at(i+1)).at(1)) }
  }
  for e in data.routes.filter(e => e.route != none) {
    let baseline = (data.positions.at(e.from).at(1)+data.positions.at(e.to).at(1))/2
    let expected = e.route.level*0.85*if e.route.side == "above" {1} else {-1}
    assert(calc.abs(point(e.path, 0.5).at(1) - baseline - expected) < 0.00001)
  }
  let shuffled = diagram-data(edges: case.edges.rev(), incoming: case.incoming, outgoing: case.outgoing, layout: case.layout)
  assert(data.positions == shuffled.positions)
  for e in data.routes { assert(e.path == shuffled.routes.find(r => r.id == e.id).path) }
  assert(data.edges.len()-data.vertices.len()+1 == case.loops)
  for v in data.vertices.filter(v => v.role == "interaction") {
    let incident = data.edges.filter(e => e.from == v.id or e.to == v.id)
    assert(incident.len() == 3 and incident.filter(e => e.particle == "photon").len() == 1)
    assert(incident.filter(e => e.particle == "fermion" and e.from == v.id).len() == 1)
    assert(incident.filter(e => e.particle == "fermion" and e.to == v.id).len() == 1)
  }
  for e in data.routes { assert(hits(e.path, e, data.vertices, data.positions).len() == 0) }
  [PASS #case.name\ ]
}
// Pure geometry: scalar/custom styles work just like QED, and anchors are exact.
#let fixed = diagram-data(vertices: ((id: "a", at: (10, 4)), (id: "b"), (id: "c", at: (18, 4))),
  edges: (("a", "b"), ("b", "c"), ("a", "c", (route: (side: "below", level: 2)))),
  layout: (main-lines: (("a", "b", "c"),)))
#assert(fixed.positions.a == (10, 4) and fixed.positions.c == (18, 4) and fixed.positions.b == (14, 4))
#assert(point(fixed.routes.last().path, 0.5).at(1) < 4)
#let backward = diagram-data(vertices: fixed.vertices, edges: (("a", "b"), ("b", "c"), ("c", "a", (route: (side: "below", level: 2)))),
  layout: (main-lines: (("a", "b", "c"),)))
#assert(point(backward.routes.last().path, 0.5) == point(fixed.routes.last().path, 0.5))
// External-order alone must work, even without a backbone.
#let ordered = diagram-data(("i", "v"), ("j", "v"), ("v", "o"), ("v", "k"),
  incoming: ("i", "j"), outgoing: ("o", "k"), layout: (incoming-order: ("j", "i"), outgoing-order: ("k", "o")))
#assert(ordered.positions.j.at(1) > ordered.positions.i.at(1) and ordered.positions.k.at(1) > ordered.positions.o.at(1))
#for gap in (2.4, 3.6) {
  for main in ((), (("a", "b"),)) {
    let s = diagram-data(("i", "a"), ("j", "a"), ("a", "b"), ("b", "o"), ("b", "k"),
      incoming: ("i", "j"), outgoing: ("o", "k"),
      layout: (main-lines: main, incoming-order: ("i", "j"), outgoing-order: ("o", "k"), external-gap: gap))
    assert(calc.abs(s.positions.i.at(1)-s.positions.j.at(1) - gap) < 0.00001)
    assert(calc.abs(s.positions.o.at(1)-s.positions.k.at(1) - gap) < 0.00001)
  }
}
