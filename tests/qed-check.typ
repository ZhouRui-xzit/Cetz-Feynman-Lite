#import "../lib.typ": diagram-data
#import "../src/layout.typ": hits, neighbours
#import "../src/geometry.typ": point
#import "../src/paths.typ": distance
#import "../examples/data/qed-cases.typ": cases
#for case in cases {
  let data = diagram-data(edges: case.edges, incoming: case.incoming, outgoing: case.outgoing)
  let ids = data.vertices.map(v => v.id)
  // Establish connectedness before using L = E - V + 1.
  let reached = (ids.first(),)
  let i = 0
  while i < reached.len() {
    for id in neighbours(data, reached.at(i), ids) {
      if not reached.contains(id) { reached.push(id) }
    }
    i += 1
  }
  assert(reached.len() == ids.len(), message: case.name + ": disconnected")
  assert(data.edges.len()-data.vertices.len()+1 == case.loops, message: case.name + ": wrong loop count")
  for v in data.vertices {
    let incident = data.edges.filter(e => e.from == v.id or e.to == v.id)
    if v.role == "interaction" {
      assert(incident.len() == 3, message: case.name + ": vertex must have degree three")
      assert(incident.filter(e => e.particle == "photon").len() == 1)
      let fermions = incident.filter(e => e.particle == "fermion")
      assert(fermions.len() == 2 and fermions.filter(e => e.to == v.id).len() == 1 and fermions.filter(e => e.from == v.id).len() == 1,
        message: case.name + ": inconsistent fermion flow")
    } else { assert(incident.len() == 1) }
  }
  for e in data.routes {
    assert(hits(e.path, e, data.vertices, data.positions).len() == 0)
    assert(distance(point(e.path, 0), data.positions.at(e.from)) < 0.00001)
    assert(distance(point(e.path, 1), data.positions.at(e.to)) < 0.00001)
    assert(e.start < e.end)
  }
  let shuffled = diagram-data(edges: case.edges.rev(), incoming: case.incoming.rev(), outgoing: case.outgoing.rev())
  assert(data.positions == shuffled.positions)
  for e in data.routes { assert(e.path == shuffled.routes.find(r => r.id == e.id).path) }
  [PASS #case.name (#case.loops loops)\ ]
}
