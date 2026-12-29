#import "../lib.typ": diagram-data
#import "../examples/data/multiloop.typ": cases, topology
#import "../src/geometry.typ": point
#for c in cases {
  for mode in (false, true) {
    let d = diagram-data(..topology(c), layout: (infer: mode))
    let routes = d.routes.map(e => (
      a: e.from, b: e.to, id: e.id,
      points: if e.path.kind == "line" {e.path.points} else {range(97).map(i => point(e.path, i/96))}))
    metadata((case: c.id, infer: mode, routes: routes, positions: d.positions))
  }
}
