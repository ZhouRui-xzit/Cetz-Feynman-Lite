// typst compile examples/compton-u.typ output/compton-u.pdf --root .
#import "@preview/cetz:0.5.2"
#import "../lib.typ": feynman
#import "data/qed-constrained.typ": constrained
#let case = constrained.at(1)
#let momenta = (
  "in": (label: $p_1$, side: "left"),
  out: (label: $p_3$, side: "left"),
  middle: (label: $q$, side: "left", offset: 0.3),
  gin: (label: $p_2$, side: "right", at: 0.22, span: 0.22, offset: 0.32),
  gout: (label: $p_4$, side: "right", at: 0.78, span: 0.22, offset: 0.32),
)
#let edges = case.edges.map(e => (..e, momentum: momenta.at(e.id)))
#let vertices = (
  (id: "i", role: "incoming", label: $e^-$, label-offset: (-0.4, 0)),
  (id: "j", role: "incoming", label: $gamma$, label-offset: (-0.4, 0)),
  (id: "o", role: "outgoing", label: $e^-$, label-offset: (0.4, 0)),
  (id: "k", role: "outgoing", label: $gamma$, label-offset: (0.4, 0)),
  (id: "a"), (id: "b"),
)
#let diagram = cetz.canvas(length: 12mm, {
  feynman(vertices: vertices, edges: edges, layout: case.layout, crossing-gap: 0.12)
})
#set page(width: auto, height: auto, margin: 12mm)
#set text(size: 11pt)
#align(center)[
  *Compton scattering: u channel*

  $e^- (p_1) + gamma(p_2) -> e^- (p_3) + gamma(p_4)$

  LEFT: incoming #h(20mm) RIGHT: outgoing

  #diagram

  $q = p_1 - p_4 = p_3 - p_2 quad u = q^2$

  Photon $p_2$: lower left → right vertex.

  Photon $p_4$: left vertex → lower right.
]
