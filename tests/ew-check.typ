#import "../lib.typ": diagram-data
#import "../src/layout.typ": neighbours, hits
#import "../examples/data/ew-cases.typ": cases, vertices
#for case in cases {
  let data = diagram-data(vertices: vertices(case), edges: case.edges, layout: case.at("layout", default: (:)))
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
      assert(incident.len() == 3)
      assert(incident.map(e => case.charges.at(e.id)*(if e.to == v.id {1} else {-1})).sum() == 0)
      let matter = incident.filter(e => e.particle == "fermion")
      assert(matter.len() == 2)
      assert(matter.filter(e => if e.arrow == "backward" {e.from == v.id} else {e.to == v.id}).len() == 1)
    }
  }
  for route in data.routes { assert(hits(route.path, route, data.vertices, data.positions).len() == 0) }
  [PASS #case.title / #case.subtitle\ ]
}
