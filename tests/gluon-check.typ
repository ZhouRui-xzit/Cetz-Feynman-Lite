#import "../lib.typ": diagram-data
#import "../src/layout.typ": neighbours, hits
#import "../examples/data/gluon-cases.typ": cases
#import "../src/strokes.typ": stroke-points
#import "../src/paths.typ": frame, distance
#for case in cases {
  let data = diagram-data(edges: case.edges, incoming: case.incoming, outgoing: case.outgoing, layout: case.at("layout", default: (:)))
  let ids = data.vertices.map(v => v.id)
  let reached = (ids.first(),)
  let i = 0
  while i < reached.len() {
    for id in neighbours(data, reached.at(i), ids) { if not reached.contains(id) { reached.push(id) } }
    i += 1
  }
  assert(reached.len() == ids.len())
  assert(data.edges.len()-ids.len()+1 == case.loops)
  for v in data.vertices {
    let incident = data.edges.filter(e => e.from == v.id or e.to == v.id)
    if v.role != "interaction" {
      assert(incident.len() == 1 and incident.first().particle == "gluon")
    } else {
      let matter = incident.filter(e => e.particle != "gluon")
      if matter.len() == 0 { assert((3, 4).contains(incident.len())) }
      else {
        assert(incident.len() == 3 and matter.len() == 2 and matter.first().particle == matter.last().particle)
        assert(matter.filter(e => e.from == v.id).len() == 1 and matter.filter(e => e.to == v.id).len() == 1)
      }
    }
  }
  for e in data.routes {
    if e.particle == "gluon" {
      assert(e.style.line == "coil" and e.arrow == "none")
      let points = stroke-points(e)
      assert(distance(points.first(), frame(e.table, e.start).point) < 1e-8)
      assert(distance(points.last(), frame(e.table, e.end).point) < 1e-8)
    }
    assert(hits(e.path, e, data.vertices, data.positions).len() == 0)
  }
  [PASS #case.name\ ]
}
// A very short edge must fit a reduced half turn without exceeding its ends.
#for length in (0.01, 0.1, 0.4, 2.0) {
  let data = diagram-data(vertices: ((id: "a", at: (0, 0), marker: "none"), (id: "b", at: (length, 0), marker: "none")), edges: (("a", "b", (particle: "gluon")),))
  let points = stroke-points(data.routes.first())
  assert(distance(points.first(), (0, 0)) < 1e-8)
  assert(distance(points.last(), (length, 0)) < 1e-8)
  assert(points.all(p => p.at(0) >= -1e-8 and p.at(0) <= length + 1e-8))
}
