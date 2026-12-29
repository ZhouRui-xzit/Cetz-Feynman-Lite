// Specifications use only public diagram-data arguments. Positions are in canvas units.
#let f = "fermion"
#let g = "gluon"
#let p = "photon"
#let h = "ghost"
#let s = "scalar"
#let edge(a, b, particle, ..opts) = (from: a, to: b, particle: particle, ..opts.named())
#let v(id, x, y, role: "interaction") = (id: id, at: (x, y), role: role)
#let ends(x, y: 0) = (v("i", -x, y, role: "incoming"), v("o", x, y, role: "outgoing"))
#let chain(ids, particle: f) = range(ids.len()-1).map(i => edge(ids.at(i), ids.at(i+1), particle))
#let spec(id, theory, title, n, args, gap: 0, unit: 5.8mm, note: [Fixed vertices]) = (
  id: id, theory: theory, title: title, loops: n, gap: gap, unit: unit, note: note,
  // Keep IDs stable when reversing the input to test route determinism.
  args: (..args, edges: args.edges.enumerate().map(((i, e)) => (id: "e"+str(i), ..e))),
)
#let spine(ids, extras) = {
  let line = ("i", ..ids, "o")
  (edges: chain(line) + extras, incoming: ("i",), outgoing: ("o",), layout: (main-lines: (line,),))
}
#let rainbow(n, particle, crossed: false, labels: false) = {
  let ids = range(2*n).map(i => "v"+str(i))
  spine(ids, range(n).map(i => {
    let data = edge(ids.at(i), ids.at(if crossed {n+i} else {-1-i}), particle,
      id: "bridge"+str(i), route: (level: if crossed {n} else if labels and i == 0 {n+1} else {n - i},))
    if labels {
      data.insert("momentum", (label: ($k$, $ell$).at(i), span: 0.23, offset: 0.19, label-offset: 0.30))
    }
    data
  }))
}
#let bridge = [Main line and stacked bridges]
#let pol = spine(("a", "b"), (
  edge("a", "c", p), edge("c", "d", f, bend: 1), edge("d", "c", f, bend: 1), edge("d", "b", p),
))
#let exchange(particle, ghost: false) = {
  let matter = if ghost {h} else {f}
  (vertices: (..ends(5.2), v("a", -3, 0), v("b", 0, 1.9), v("c", 3, 0), v("d", 0, -1.9)),
   edges: (edge("i", "a", particle), edge("c", "o", particle),
     edge("a", "b", matter, bend: 0.38), edge("b", "c", matter, bend: 0.38),
     edge("c", "d", matter, bend: 0.38), edge("d", "a", matter, bend: 0.38),
     edge("b", "d", particle)))
}
#let qed = (
  spec("E1", "QED", [Nested photons], 2, rainbow(2, p, labels: true), unit: 6.6mm,
    note: [Main line and momentum arrows]),
  spec("E2", "QED", [Crossed photons], 2, rainbow(2, p, crossed: true), gap: 0.13, unit: 6.6mm,
    note: [Gap on the lower wave]),
  spec("E3", "QED", [Vacuum polarization insertion], 2, pol, unit: 9.1mm,
    note: [Off-axis loop with automatic placement]),
  spec("E4", "QED", [Photon self-energy], 2, exchange(p), unit: 6.8mm,
    note: [Closed fermion flow and photon exchange]),
  spec("E5", "QED", [Three crossed photons], 3, rainbow(3, p, crossed: true), gap: 0.13, unit: 4.85mm,
    note: [Three pairwise crossings]),
  spec("E6", "QED", [Four nested photons], 4, rainbow(4, p), unit: 3.8mm,
    note: bridge),
)
#let three-g = (vertices: (..ends(5), v("a", -2.8, 0), v("b", 0, 0), v("c", 2.8, 0), v("d", 0, 2.5)),
  edges: chain(("i", "a", "b", "c", "o")) + ("a", "b", "c").map(x => edge(x, "d", g)))
#let sunset(particle) = (
  vertices: (..ends(5.4), v("a", -2.4, 0), v("b", 2.4, 0)),
  edges: (edge("i", "a", particle), edge("b", "o", particle),
    ..(-0.8, 0, 0.8).map(b => edge("a", "b", particle, bend: b))))
#let ladder(n, rail: g) = {
  let x = n*1.5
  let vs = (..ends(x+2.3), v("a", -x, 0), v("b", x, 0))
  let es = (edge("i", "a", g), edge("b", "o", g))
  let top = ("a",)
  let bot = ("a",)
  for i in range(1, n) {
    let t = "t"+str(i)
    let u = "u"+str(i)
    vs += (v(t, 3*i - x, 1.9), v(u, 3*i - x, -1.9))
    top.push(t)
    bot.push(u)
    es.push(edge(t, u, g))
  }
  top.push("b")
  bot.push("b")
  (vertices: vs, edges: es+chain(top, particle: rail)+chain(bot.rev(), particle: rail))
}
#let qcd = (
  spec("G1", "QCD", [Crossed gluons], 2, rainbow(2, g, crossed: true), gap: 0.13, unit: 6.6mm,
    note: [Crossing gaps do not apply to coils]),
  spec("G2", "QCD", [Non-Abelian quark self-energy], 2, three-g, unit: 7mm,
    note: [Three gluons meet at one vertex]),
  spec("G3", "QCD", [Ghost loop with gluon exchange], 2, exchange(g, ghost: true), unit: 6.8mm,
    note: [Arrows trace ghost flow]),
  spec("G4", "QCD", [Gluon sunset], 2, sunset(g), unit: 6.6mm,
    note: [Three lines between four-gluon vertices]),
  spec("G5", "QCD", [Quark loop with two gluon rungs], 3, ladder(3, rail: f), unit: 5.4mm,
    note: [Closed quark flow]),
  spec("G6", "QCD", [Pure-gluon ladder], 4, ladder(4), unit: 4.45mm,
    note: [Thirteen coiled propagators]),
)
#let double-box(crossed: false) = {
  let top = ("i1", "a", "b", "c", "o1")
  let bot = ("i2", "d", "e", "f", "o2")
  (edges: chain(top)+chain(bot)+(
    edge("a", if crossed {"e"} else {"d"}, p),
    edge("b", if crossed {"d"} else {"e"}, p), edge("c", "f", p)),
    incoming: ("i1", "i2"), outgoing: ("o1", "o2"), layout: (main-lines: (top, bot)))
}
#let others = (
  spec("S1", "phi4", [$phi^4$ sunset], 2, sunset(s), unit: 6.6mm,
    note: [Three dashed internal lines]),
  spec("S2", "phi4", [$phi^4$ basketball], 3, (
    edges: range(4).map(i => edge("a", "b", s)),), unit: 12mm,
    note: [Automatic routing of four parallel edges]),
  spec("S3", "phi4", [$phi^4$ double triangle], 4, (
    edges: (edge("a", "b", s), edge("b", "c", s), edge("c", "a", s))*2,), unit: 10mm,
    note: [Automatic cycle and parallel routing]),
  spec("Y1", "Yukawa", [Yukawa self-energy], 3, rainbow(3, s), unit: 4.9mm,
    note: bridge),
  spec("B1", "QED", [Planar double box], 2, double-box(), unit: 7.5mm,
    note: [Two fermion lines and three photons]),
  spec("B2", "QED", [Crossed double box], 2, double-box(crossed: true), gap: 0.13, unit: 7.5mm,
    note: [Photon crossing between fermion lines]),
)
#let cases = qed+qcd+others

// Keep only physics and stable IDs when evaluating automatic placement.
#let topology(c) = {
  let vs = c.args.at("vertices", default: ())
  let external(role) = c.args.at(role, default: vs.filter(v => v.role == role).map(v => v.id))
  let edges = c.args.edges.map(e => (id: e.id, from: e.from, to: e.to, particle: e.particle))
  (edges: edges, incoming: external("incoming"), outgoing: external("outgoing"))
}
