// Selected connected QCD contributions, not complete scattering amplitudes.
#let edge(id, a, b, particle) = (id: id, from: a, to: b, particle: particle)
#let g(id, a, b) = edge(id, a, b, "gluon")
#let q(id, a, b) = edge(id, a, b, "fermion")
#let ladder(loops, gluons: false) = {
  let n = loops + 1
  let upper = range(n).map(i => "a" + str(i))
  let lower = range(n).map(i => "b" + str(i))
  let line = if gluons {g} else {q}
  let edges = (line("in1", "i", upper.first()), line("out1", upper.last(), "o"),
    line("in2", "j", lower.first()), line("out2", lower.last(), "k"))
  for i in range(n) { edges.push(g("rung" + str(i), upper.at(i), lower.at(i))) }
  for i in range(n - 1) {
    edges.push(line("top" + str(i), upper.at(i), upper.at(i+1)))
    edges.push(line("bottom" + str(i), lower.at(i), lower.at(i+1)))
  }
  (name: if gluons {"gg -> gg"} else {"qQ -> qQ"},
    topology: if loops == 0 {"t-channel exchange"} else if loops == 1 {"one-loop box"} else {"two-loop planar double box"},
    note: if gluons {[All internal and external lines are gluons.]} else {[The two solid lines carry distinct quark flavors q and Q; arrows follow quark flow.]},
    loops: loops, incoming: ("i", "j"), outgoing: ("o", "k"),
    labels: if gluons {(i: $g(p_1)$, j: $g(p_2)$, o: $g(p_3)$, k: $g(p_4)$)}
      else {(i: $q(p_1)$, j: $Q(p_2)$, o: $q(p_3)$, k: $Q(p_4)$)},
    layout: (main-lines: (("i", ..upper, "o"), ("j", ..lower, "k"))), edges: edges)
}
#let cases = (
  ladder(0),
  (name: "qg -> qg", topology: "s-channel quark exchange", loops: 0,
    note: [One QCD Compton contribution. The u-channel quark and t-channel gluon contributions are not shown.],
    incoming: ("i", "j"), outgoing: ("o", "k"),
    labels: (i: $q(p_1)$, j: $g(p_2)$, o: $q(p_3)$, k: $g(p_4)$),
    layout: (main-lines: (("a", "b"),)),
    edges: (q("in1", "i", "a"), g("in2", "j", "a"), q("internal", "a", "b"), q("out1", "b", "o"), g("out2", "b", "k"))),
  ladder(0, gluons: true),
  ladder(1), ladder(1, gluons: true),
  ladder(2), ladder(2, gluons: true),
)
