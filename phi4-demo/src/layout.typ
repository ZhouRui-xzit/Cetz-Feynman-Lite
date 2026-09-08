// Pure data only. Coordinates are in renderer-selected units.
#let angle-type = type(0deg)
#import "ordering.typ": circular-order
#import "routing.typ": route-outside
#let layout(vertices, edges, theory: "phi4") = {
  assert(("phi4", "scalar-qed").contains(theory), message: "unknown theory")
  let vs = vertices.sorted(key: v => v.id)
  let es = edges.sorted(key: e => e.id)
  let ids = vs.map(v => v.id)
  assert(ids.dedup().len() == ids.len(), message: "duplicate vertex ID")
  assert(es.map(e => e.id).dedup().len() == es.len(), message: "duplicate edge ID")
  for v in vs {
    assert(("interaction", "incoming", "outgoing").contains(v.role), message: "unknown vertex role")
  }
  for e in es {
    assert(("scalar", "photon").contains(e.at("particle", default: "scalar")), message: "unknown particle")
    assert(theory != "phi4" or e.at("particle", default: "scalar") == "scalar", message: "photon requires scalar-qed")
    assert(ids.contains(e.from) and ids.contains(e.to), message: "unknown endpoint")
    assert(("solid", "dashed").contains(e.at("style", default: "solid")), message: "unknown edge style")
    let bend = e.at("bend", default: auto)
    assert(bend == auto or ((type(bend) == int or type(bend) == float) and calc.abs(bend) <= 1),
      message: "bend must be auto or a number in [-1, 1]")
    for key in ("loop-size", "loop-aspect") {
      let value = e.at(key, default: 1)
      assert((type(value) == int or type(value) == float) and value > 0 and value < calc.inf,
        message: key + " must be a finite positive number")
    }
    let angle = e.at("loop-angle", default: auto)
    assert(angle == auto or type(angle) == angle-type, message: "loop-angle must be auto or an angle")
    assert(e.from != e.to or bend == auto, message: "use loop parameters for self-loops")
    assert(e.from == e.to or not ("loop-size", "loop-aspect", "loop-angle").any(key => key in e),
      message: "loop parameters require a self-loop")
  }
  let degree(id) = es.fold(0, (n, e) => n + int(e.from == id) + int(e.to == id))
  let inner = vs.filter(v => v.role == "interaction")
  assert(if theory == "phi4" {(1, 2).contains(inner.len())} else {inner.len() >= 1 and inner.len() <= 6},
    message: "demo supports one or two interaction vertices for phi4; one to six for scalar-qed")
  for v in vs {
    if theory == "phi4" or v.role != "interaction" {
      assert(degree(v.id) == if v.role == "interaction" {4} else {1}, message: "invalid phi4 degree: " + v.id)
    } else {
      let scalars = es.filter(e => e.at("particle", default: "scalar") == "scalar")
      assert(scalars.filter(e => e.from == v.id).len() == 1 and scalars.filter(e => e.to == v.id).len() == 1,
        message: "scalar-qed requires one incoming and one outgoing scalar: " + v.id)
      assert((3, 4).contains(degree(v.id)), message: "scalar-qed requires one or two photons: " + v.id)
    }
  }
  let iid = inner.map(v => v.id)
  for e in es {
    assert(iid.contains(e.from) or iid.contains(e.to), message: "external-to-external edge unsupported")
  }
  let links = es.filter(e => e.from != e.to and iid.contains(e.from) and iid.contains(e.to))
  let reached = (iid.first(),)
  for _ in range(inner.len()) {
    for e in links {
      if reached.contains(e.from) or reached.contains(e.to) { reached = (reached + (e.from, e.to)).dedup() }
    }
  }
  assert(reached.len() == inner.len(), message: "disconnected interaction graph")
  // Rank the two internal vertices by attached incoming/outgoing legs.
  let score(id) = {
    let result = 0
    for v in vs.filter(v => v.role != "interaction") {
      let e = es.find(e => e.from == v.id or e.to == v.id)
      if e.from == id or e.to == id {
        result += if v.role == "incoming" {-1} else {1}
      }
    }
    result
  }
  inner = inner.sorted(key: v => (score(v.id), v.id))
  let circular-crossings = 0
  if inner.len() > 2 {
    let ordered = circular-order(inner.map(v => v.id), links)
    circular-crossings = ordered.crossings
    inner = ordered.order.map(id => inner.find(v => v.id == id))
  }
  let pos = (:)
  for (i, v) in inner.enumerate() {
    pos.insert(v.id, if inner.len() <= 2 {
      (if inner.len() == 1 {0} else {i * 2.8 - 1.4}, 0)
    } else {
      let angle = 180deg - i * 360deg / inner.len()
      (2 * calc.cos(angle), 2 * calc.sin(angle))
    })
  }
  // This first demo reserves one exterior side per role; reject crossed attachments.
  for (i, v) in inner.enumerate() {
    for role in ("incoming", "outgoing") {
      let legs = vs.filter(w => w.role == role and es.any(e =>
        (e.from == v.id and e.to == w.id) or (e.to == v.id and e.from == w.id)))
      if theory == "phi4" and inner.len() == 2 and legs.len() > 0 {
        assert((i == 0 and role == "incoming") or (i == 1 and role == "outgoing"),
          message: "demo requires incoming legs on left vertex and outgoing legs on right")
      }
      let p = pos.at(v.id)
      for (j, w) in legs.enumerate() {
        if inner.len() <= 2 {
          pos.insert(w.id, (p.at(0) + if role == "incoming" {-1.6} else {1.6},
            (j - (legs.len() - 1) / 2) * 1.5))
        } else {
          let attached = vs.filter(w => w.role != "interaction" and es.any(e =>
            (e.from == v.id and e.to == w.id) or (e.to == v.id and e.from == w.id)))
          let j = attached.position(w2 => w2.id == w.id)
          let angle = calc.atan2(..p) + (j - (attached.len() - 1) / 2) * 40deg
          pos.insert(w.id, (p.at(0) + 1.6 * calc.cos(angle), p.at(1) + 1.6 * calc.sin(angle)))
        }
      }
    }
  }
  let routes = ()
  for e in es {
    let pair = (e.from, e.to).sorted()
    let a = pos.at(pair.at(0))
    let b = pos.at(pair.at(1))
    let group = es.filter(f => (f.from, f.to).sorted() == pair)
    let k = group.position(f => f.id == e.id)
    let path = (:)
    if e.from == e.to {
      // One loop above, a second below (e.g. the one-vertex vacuum graph).
      let angle = e.at("loop-angle", default: auto)
      if angle == auto { angle = if calc.rem(k, 2) == 0 {90deg} else {-90deg} }
      let size = e.at("loop-size", default: 0.62)
      let aspect = e.at("loop-aspect", default: 1)
      path = (kind: "loop", origin: a, size: size, aspect: aspect, angle: angle)
    } else {
      let bend = e.at("bend", default: auto)
      if bend == auto {
        bend = if group.len() <= 3 {k - (group.len() - 1) / 2}
          else {2 * k / (group.len() - 1) - 1}
      }
      if bend == 0 {
        path = (kind: "line", points: (a, b))
      } else {
        let dx = b.at(0) - a.at(0)
        let dy = b.at(1) - a.at(1)
        let d = calc.sqrt(dx * dx + dy * dy)
        path = (kind: "arc", points: (a, b), bend: bend,
          radius: d * (1 + bend * bend) / (4 * calc.abs(bend)),
          start: calc.atan2(dx, dy) + (if bend > 0 {90deg} else {-90deg}) + 2 * calc.atan(bend),
          delta: -4 * calc.atan(bend))
      }
    }
    routes.push((id: e.id, from: e.from, to: e.to,
      particle: e.at("particle", default: "scalar"), arrow: theory == "scalar-qed" and e.at("particle", default: "scalar") == "scalar",
      style: e.at("style", default: "solid"), path: path))
  }
  let routed = if theory == "scalar-qed" and inner.len() > 2 {route-outside(routes, pos, es, iid)}
    else {(routes: routes, crossings: (), rerouted: ())}
  (positions: pos, routes: routed.routes, interactions: inner.map(v => v.id).sorted(),
    crossings: routed.crossings, rerouted: routed.rerouted,
    circular-crossings: circular-crossings,
    loops: es.len() - vs.len() + 1)
}

