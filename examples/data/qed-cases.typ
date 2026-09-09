// Representative spinor-QED topologies, not a complete perturbative expansion.
// No vertex coordinates or edge bends are supplied in these automatic cases.
#let f(id, a, b) = (id: id, from: a, to: b, particle: "fermion")
#let g(id, a, b) = (id: id, from: a, to: b, particle: "photon")
#let external = (f("in", "i", "a"), f("out", "d", "o"))
#let chain = (f("f1", "a", "b"), f("f2", "b", "c"), f("f3", "c", "d"))
#let cases = (
  (name: "Compton scattering: s channel", loops: 0, incoming: ("i", "j"), outgoing: ("o", "k"), edges: (
    f("in", "i", "a"), g("gin", "j", "a"), f("middle", "a", "b"), f("out", "b", "o"), g("gout", "b", "k"))),
  (name: "Compton scattering: u channel", loops: 0, incoming: ("i", "j"), outgoing: ("o", "k"), edges: (
    f("in", "i", "a"), g("gin", "j", "b"), f("middle", "a", "b"), f("out", "b", "o"), g("gout", "a", "k"))),
  (name: "Electron-muon scattering: photon exchange", loops: 0, incoming: ("i", "j"), outgoing: ("o", "k"), edges: (
    f("in", "i", "a"), f("out", "a", "o"), f("min", "j", "b"), f("mout", "b", "k"), g("exchange", "a", "b"))),
  (name: "Electron self-energy", loops: 1, incoming: ("i",), outgoing: ("o",), edges: (
    f("in", "i", "a"), f("out", "b", "o"), f("electron", "a", "b"), g("photon", "a", "b"))),
  (name: "Vacuum polarization", loops: 1, incoming: ("i",), outgoing: ("o",), edges: (
    g("in", "i", "a"), g("out", "b", "o"), f("upper", "a", "b"), f("lower", "b", "a"))),
  (name: "Electron-photon vertex correction", loops: 1, incoming: ("i",), outgoing: ("o", "k"), edges: (
    f("in", "i", "a"), f("out", "c", "o"), f("f1", "a", "b"), f("f2", "b", "c"), g("virtual", "a", "c"), g("external", "b", "k"))),
  (name: "Two-photon exchange box", loops: 1, incoming: ("i", "j"), outgoing: ("o", "k"), edges: (
    f("in", "i", "a"), f("out", "b", "o"), f("electron", "a", "b"),
    f("min", "j", "d"), f("mout", "c", "k"), f("muon", "d", "c"), g("g1", "a", "d"), g("g2", "b", "c"))),
  (name: "Two-loop self-energy: nested rainbow", loops: 2, incoming: ("i",), outgoing: ("o",),
    edges: external + chain + (g("outer", "a", "d"), g("inner", "b", "c"))),
  (name: "Two-loop self-energy: crossed photons", loops: 2, incoming: ("i",), outgoing: ("o",),
    edges: external + chain + (g("g1", "a", "c"), g("g2", "b", "d"))),
  (name: "Two-loop self-energy: vacuum-polarization insertion", loops: 2, incoming: ("i",), outgoing: ("o",),
    edges: external + (f("electron", "a", "d"), g("g1", "a", "b"), g("g2", "c", "d"), f("upper", "b", "c"), f("lower", "c", "b"))),
)
