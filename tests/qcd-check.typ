#import "../lib.typ": diagram-data
#import "../src/layout.typ": neighbours, hits
#import "../src/strokes.typ": stroke-points
#import "../src/paths.typ": frame, distance
#import "../examples/data/qcd-cases.typ": cases
#for case in cases {
  let data = diagram-data(edges: case.edges, incoming: case.incoming, outgoing: case.outgoing, layout: case.layout)
  let ids = data.vertices.map(v => v.id)
  let reached = (ids.first(),)
  let i = 0
  while i < reached.len() {
    for id in neighbours(data, reached.at(i), ids) { if not reached.contains(id) { reached.push(id) } }
    i += 1
  }
  assert(reached.len() == ids.len())
  assert(data.edges.len() - ids.len() + 1 == case.loops)
  for v in data.vertices {
    let incident = data.edges.filter(e => e.from == v.id or e.to == v.id)
    if v.role != "interaction" { assert(incident.len() == 1) }
    else {
      let matter = incident.filter(e => e.particle == "fermion")
      if matter.len() == 0 { assert((3, 4).contains(incident.len())) }
      else {
        assert(incident.len() == 3 and matter.len() == 2)
        assert(matter.filter(e => e.from == v.id).len() == 1)
        assert(matter.filter(e => e.to == v.id).len() == 1)
      }
    }
  }
  for route in data.routes {
    assert(hits(route.path, route, data.vertices, data.positions).len() == 0)
    let points = stroke-points(route)
    assert(distance(points.first(), frame(route.table, route.start).point) < 1e-8)
    assert(distance(points.last(), frame(route.table, route.end).point) < 1e-8)
  }
  [PASS #case.name / #case.topology\ ]
}
