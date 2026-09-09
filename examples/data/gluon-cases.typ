// Selected QCD drawing topologies; no amplitudes or color factors are evaluated.
#let edge(id, a, b, particle, ..options) = (id: id, from: a, to: b, particle: particle, ..options.named())
#let g(id, a, b, ..options) = edge(id, a, b, "gluon", ..options)
#let cases = (
  (name: "Three-gluon vertex", note: "The elementary three-gluon interaction.", loops: 0,
    incoming: ("i",), outgoing: ("o1", "o2"), edges: (g("in", "i", "v"), g("out1", "v", "o1"), g("out2", "v", "o2"))),
  (name: "Four-gluon vertex", note: "A contact contribution to gluon-gluon scattering.", loops: 0,
    incoming: ("i1", "i2"), outgoing: ("o1", "o2"), edges: (g("in1", "i1", "v"), g("in2", "i2", "v"), g("out1", "v", "o1"), g("out2", "v", "o2"))),
  (name: "Gluon-gluon scattering: s-channel exchange", note: "One exchange contribution; the contact, t and u contributions are not shown.", loops: 0,
    incoming: ("i1", "i2"), outgoing: ("o1", "o2"), layout: (main-lines: (("a", "b"),)),
    edges: (g("in1", "i1", "a"), g("in2", "i2", "a"), g("exchange", "a", "b"), g("out1", "b", "o1"), g("out2", "b", "o2"))),
  (name: "Gluon self-energy: gluon loop", note: "Two internal gluon propagators join two three-gluon vertices.", loops: 1,
    incoming: ("i",), outgoing: ("o",), layout: (main-lines: (("i", "a", "b", "o"),)),
    edges: (g("in", "i", "a"), g("out", "b", "o"),
      g("upper", "a", "b", route: (side: "above", level: 1)), g("lower", "a", "b", route: (side: "below", level: 1)))),
  (name: "Gluon self-energy: ghost loop", note: "Dotted arrows show ghost flow; ghosts are internal fields, not external particles.", loops: 1,
    incoming: ("i",), outgoing: ("o",), layout: (main-lines: (("i", "a", "b", "o"),)),
    edges: (g("in", "i", "a"), g("out", "b", "o"),
      edge("upper", "a", "b", "ghost", route: (side: "above", level: 1)), edge("lower", "b", "a", "ghost", route: (side: "below", level: 1)))),
  (name: "Gluon self-energy: quark loop", note: "Solid arrows show a closed quark-flow loop.", loops: 1,
    incoming: ("i",), outgoing: ("o",), layout: (main-lines: (("i", "a", "b", "o"),)),
    edges: (g("in", "i", "a"), g("out", "b", "o"),
      edge("upper", "a", "b", "fermion", route: (side: "above", level: 1)), edge("lower", "b", "a", "fermion", route: (side: "below", level: 1)))),
)
