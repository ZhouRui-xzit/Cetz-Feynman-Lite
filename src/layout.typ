// All paths run from the declared edge.from to edge.to. No ID-based arrow sign.
#let layout(graph) = {
  let positions = (:)
  let vs = graph.vertices
  let external-x = calc.max(2.8, (vs.filter(v => v.role == "interaction").len()-1)*1.4 + 1.6)
  for v in vs {
    let peers = vs.filter(w => w.role == v.role).sorted(key: w => w.id)
    let i = peers.position(w => w.id == v.id)
    positions.insert(v.id, if v.at != auto {v.at} else if v.role == "interaction" {
      ((i - (peers.len()-1)/2)*2.8, 0)
    } else {
      (if v.role == "incoming" {-external-x} else {external-x}, (i - (peers.len()-1)/2)*1.5)
    })
  }
  let routes = graph.edges.map(e => {
    let a = positions.at(e.from)
    let b = positions.at(e.to)
    let pair = (e.from, e.to).sorted()
    let group = graph.edges.filter(f => (f.from, f.to).sorted() == pair).sorted(key: f => f.id)
    let k = group.position(f => f.id == e.id)
    let path = if e.from == e.to {
      (kind: "loop", origin: a, size: e.loop-size, aspect: e.loop-aspect,
        angle: if e.loop-angle == auto {90deg + k*360deg/group.len()} else {e.loop-angle})
    } else {
      assert(a != b, message: "distinct endpoints have coincident coordinates")
      if e.controls != none {
        (kind: "cubic", points: (a, ..e.controls, b))
      } else {
        let bend = if e.bend != auto {e.bend} else {
          let value = if group.len() <= 3 {(k - (group.len()-1)/2)*0.6} else {2*k/(group.len()-1)-1}
          value * if e.from == pair.first() {1} else {-1}
        }
        if bend == 0 {(kind: "line", points: (a, b))} else {
          let dx = b.at(0)-a.at(0)
          let dy = b.at(1)-a.at(1)
          let d = calc.sqrt(dx*dx + dy*dy)
          (kind: "arc", points: (a, b), radius: d*(1+bend*bend)/(4*calc.abs(bend)),
            start: calc.atan2(dx, dy) + (if bend > 0 {90deg} else {-90deg}) + 2*calc.atan(bend),
            delta: -4*calc.atan(bend))
        }
      }
    }
    (..e, path: path)
  })
  (..graph, positions: positions, routes: routes)
}
