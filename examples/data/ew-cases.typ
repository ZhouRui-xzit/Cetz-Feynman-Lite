// charge is recorded separately in units of e/3 for exact fixture checks.
#let f(id, a, b, ..opts) = (id: id, from: a, to: b, particle: "fermion", ..opts.named())
#let w(id, a, b, ..opts) = (id: id, from: a, to: b, particle: "photon", ..opts.named())
#let box(rare: false) = (
  title: if rare {$b -> s nu_l overline(nu)_l$} else {$mu^- -> nu_mu e^- overline(nu)_e$},
  subtitle: if rare {"One-loop WW box contribution"} else {"One-loop WZ box contribution"},
  loops: 1, incoming: ("i",), outgoing: ("o", "k", "j"),
  labels: if rare {(i: $b(p)$, o: $s(p_1)$, k: $nu_l(p_2)$, j: $overline(nu)_l(p_3)$)}
    else {(i: $mu^-(p)$, o: $nu_mu(p_1)$, k: $e^-(p_2)$, j: $overline(nu)_e(p_3)$)},
  // Anchor the box and fan all three decay products to the right.
  positions: (a: (-1, 1), b: (1, 1), d: (-1, -1), c: (1, -1),
    i: (-3, 1.6), o: (3, 1.6), k: (3, -0.8), j: (3, -2.8)),
  charges: if rare {("in": -1, out: -1, lepton: 0, anti: 0, top: 2, bottom: -3, left: -3, right: 3)}
    else {("in": -3, out: 0, lepton: -3, anti: 0, top: -3, bottom: 0, left: 0, right: -3)},
  edges: (f("in", "i", "a"), f("out", "b", "o"), f("lepton", "c", "k"), f("anti", "d", "j", arrow: "backward"),
    f("top", "a", "b", label: if rare {$u_i$} else {$mu^-$}, label-offset: 0.32),
    f("bottom", "d", "c", label: if rare {$l^-$} else {$nu_e$}, label-offset: 0.32),
    w("left", "a", "d", label: if rare {$W^-$} else {$Z$}, label-offset: -0.4),
    w("right", "b", "c", label: if rare {$W^+$} else {$W^-$}, label-offset: 0.4)),
  note: if rare {[Parton-level rare decay. The internal up-type flavor is summed over #$u_i = u,c,t$.
    This WW box is one contribution; Z-penguin and gauge-completion terms are not included.]}
    else {[One WZ box correction to muon decay. Other box, vertex, propagator and external-leg corrections are not included.]},
)
#let cases = (
  (title: $W^- -> e^- overline(nu)_e$, subtitle: "Tree-level charged-current decay", loops: 0,
    incoming: ("i",), outgoing: ("o", "j"), labels: (i: $W^-(p)$, o: $e^-(p_1)$, j: $overline(nu)_e(p_2)$),
    charges: ("in": -3, electron: -3, anti: 0),
    edges: (w("in", "i", "a"), f("electron", "a", "o"), f("anti", "a", "j", arrow: "backward")),
    note: [The antineutrino is outgoing even though its fermion-flow arrow points toward the vertex.]),
  (title: $Z -> e^- e^+$, subtitle: "Tree-level neutral-current decay", loops: 0,
    incoming: ("i",), outgoing: ("o", "j"), labels: (i: $Z(p)$, o: $e^-(p_1)$, j: $e^+(p_2)$),
    charges: ("in": 0, electron: -3, positron: 3),
    edges: (w("in", "i", "a"), f("electron", "a", "o"), f("positron", "a", "j", arrow: "backward")),
    note: [The positron arrow is opposite to its outgoing momentum.]),
  (title: $t -> b W^+$, subtitle: "Tree-level top-quark decay", loops: 0,
    incoming: ("i",), outgoing: ("o", "j"), labels: (i: $t(p)$, o: $b(p_1)$, j: $W^+(p_2)$),
    charges: ("in": 2, bottom: -1, boson: 3),
    edges: (f("in", "i", "a"), f("bottom", "a", "o"), w("boson", "a", "j")),
    note: [Quark flow continues from t to b; the W carries positive electric charge.]),
  (title: $mu^- -> nu_mu e^- overline(nu)_e$, subtitle: "Tree-level three-body decay", loops: 0,
    incoming: ("i",), outgoing: ("o", "k", "j"), labels: (i: $mu^-(p)$, o: $nu_mu(p_1)$, k: $e^-(p_2)$, j: $overline(nu)_e(p_3)$),
    layout: (main-lines: (("a", "b"),)), charges: ("in": -3, nu: 0, electron: -3, anti: 0, boson: -3),
    edges: (f("in", "i", "a"), f("nu", "a", "o"), w("boson", "a", "b", label: $W^(-*)$),
      f("electron", "b", "k"), f("anti", "b", "j", arrow: "backward")),
    note: [The exchanged W is off shell. All three right-hand external legs are decay products.]),
  box(), box(rare: true),
)
#let vertices(case) = case.edges.map(e => (e.from, e.to)).flatten().dedup().map(id => {
  let role = if case.incoming.contains(id) {"incoming"} else if case.outgoing.contains(id) {"outgoing"} else {"interaction"}
  (id: id, role: role, at: case.at("positions", default: (:)).at(id, default: auto),
    label: case.labels.at(id, default: none), label-offset: if role == "incoming" {(-0.8, 0)} else {(0.8, 0)})
})
