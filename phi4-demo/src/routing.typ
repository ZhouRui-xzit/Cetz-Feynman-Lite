#import "geometry.typ": point, wave
#let distance(a, b) = calc.sqrt(calc.pow(a.at(0) - b.at(0), 2) + calc.pow(a.at(1) - b.at(1), 2))
#let cross(a, b) = a.at(0)*b.at(1) - a.at(1)*b.at(0)
#let sub(a, b) = (a.at(0) - b.at(0), a.at(1) - b.at(1))
#let sample(path, n: 24) = range(n + 1).map(i => point(path, i/n))
#let intersection(a, b, c, d) = {
  if (calc.max(a.at(0), b.at(0)) < calc.min(c.at(0), d.at(0)) - 0.00001 or
    calc.max(c.at(0), d.at(0)) < calc.min(a.at(0), b.at(0)) - 0.00001 or
    calc.max(a.at(1), b.at(1)) < calc.min(c.at(1), d.at(1)) - 0.00001 or
    calc.max(c.at(1), d.at(1)) < calc.min(a.at(1), b.at(1)) - 0.00001) { return none }
  let u = sub(b, a)
  let v = sub(d, c)
  let det = cross(u, v)
  if calc.abs(det) < 0.00000001 { return none }
  let t = cross(sub(c, a), v)/det
  let s = cross(sub(c, a), u)/det
  if t < -0.00001 or t > 1.00001 or s < -0.00001 or s > 1.00001 { return none }
  (position: (a.at(0) + t*u.at(0), a.at(1) + t*u.at(1)), t: t, s: s)
}
#let hits(a, b) = {
  let result = ()
  for i in range(a.len() - 1) {
    for j in range(b.len() - 1) {
      let hit = intersection(a.at(i), a.at(i+1), b.at(j), b.at(j+1))
      if hit != none and not result.any(h => distance(h.position, hit.position) < 0.03) {
        result.push((position: hit.position, ta: (i + hit.t)/(a.len() - 1), tb: (j + hit.s)/(b.len() - 1)))
      }
    }
  }
  result
}
#let route-hits(a, b, pa, pb, positions) = {
  let shared = (a.from, a.to).filter(id => (b.from, b.to).contains(id))
  hits(pa, pb).filter(h => not shared.any(id => distance(h.position, positions.at(id)) < 0.2))
}
#let segment-distance(p, a, b) = {
  let v = sub(b, a)
  let w = sub(p, a)
  let d = v.at(0)*v.at(0) + v.at(1)*v.at(1)
  let t = if d < 0.00000001 {0} else {calc.max(0, calc.min(1, (w.at(0)*v.at(0) + w.at(1)*v.at(1))/d))}
  distance(p, (a.at(0) + t*v.at(0), a.at(1) + t*v.at(1)))
}
#let clear-vertices(edge, pts, positions) = positions.keys().filter(id => not (edge.from, edge.to).contains(id)).all(id =>
  range(pts.len() - 1).all(i => segment-distance(positions.at(id), pts.at(i), pts.at(i+1)) > 0.22))
#let outer-path(a, b, height) = {
  let v = sub(b, a)
  let d = distance(a, b)
  let nx = -v.at(1)/d
  let ny = v.at(0)/d
  (kind: "cubic", points: (a,
    (a.at(0) + v.at(0)*0.12 + nx*height, a.at(1) + v.at(1)*0.12 + ny*height),
    (b.at(0) - v.at(0)*0.12 + nx*height, b.at(1) - v.at(1)*0.12 + ny*height), b))
}
#let route-outside(routes, positions, edges, interactions) = {
  let paths = routes.map(e => sample(e.path))
  let changed = ()
  // Two deterministic greedy passes. Only automatic internal photon paths move.
  for _ in range(2) {
    for (i, e) in routes.enumerate() {
      if (e.particle != "photon" or e.from == e.to or
        not interactions.contains(e.from) or not interactions.contains(e.to) or
        edges.find(f => f.id == e.id).at("bend", default: auto) != auto) { continue }
      let cost(pts) = routes.enumerate().fold(0, (n, item) => {
        let (j, f) = item
        n + if i == j {0} else {route-hits(e, f, pts, paths.at(j), positions).len()}
      })
      let best = cost(paths.at(i))
      if best == 0 { continue }
      let chosen = e.path
      let points = paths.at(i)
      for h in (3.6, -3.6, 4.8, -4.8, 6.0, -6.0) {
        let pair = (e.from, e.to).sorted()
        let candidate = outer-path(positions.at(pair.first()), positions.at(pair.last()), h)
        let pts = sample(candidate)
        if not clear-vertices(e, pts, positions) { continue }
        let score = cost(pts)
        if score < best {
          best = score
          chosen = candidate
          points = pts
        }
        if best == 0 { break }
      }
      if chosen != e.path {
        routes.at(i).path = chosen
        paths.at(i) = points
        changed.push(e.id)
      }
    }
  }
  let crossings = ()
  for (i, e) in routes.enumerate() {
    for j in range(i + 1, routes.len()) {
      for h in route-hits(e, routes.at(j), paths.at(i), paths.at(j), positions) {
        crossings.push((a: e.id, b: routes.at(j).id, position: h.position))
      }
    }
  }
  (routes: routes, crossings: crossings, rerouted: changed.dedup())
}

// Cut real path segments rather than covering them with a background-colored patch.
#let split-at-crossings(pts, centers, radius: 0.14) = {
  let chunks = ()
  let chunk = (pts.first(),)
  for i in range(pts.len() - 1) {
    if centers.any(c => segment-distance(c, pts.at(i), pts.at(i+1)) < radius) {
      if chunk.len() > 1 { chunks.push(chunk) }
      chunk = (pts.at(i+1),)
    } else { chunk.push(pts.at(i+1)) }
  }
  if chunk.len() > 1 { chunks.push(chunk) }
  chunks
}
#let crossing-display(result) = {
  let paths = result.routes.map(e => if e.particle == "photon" {wave(e.path)} else {sample(e.path, n: 120)})
  let gaps = result.routes.map(_ => ())
  let centers = ()
  let pairs = result.crossings.map(c => (c.a, c.b)).dedup()
  for (a, b) in pairs {
    let i = result.routes.position(e => e.id == a)
    let j = result.routes.position(e => e.id == b)
    let actual = route-hits(result.routes.at(i), result.routes.at(j), paths.at(i), paths.at(j), result.positions)
    let locations = actual.map(h => h.position)
    gaps.at(j) += locations
    centers += locations
  }
  (paths: paths, gaps: gaps, centers: centers)
}
