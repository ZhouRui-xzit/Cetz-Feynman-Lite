// typst compile examples/bhabha.typ output/bhabha.pdf --root .
// typst compile examples/bhabha.typ output/bhabha-{p}.png --format png --ppi 140 --root .
#import "@preview/cetz:0.5.3"
#import "../lib.typ": feynman
#set page(width: 170mm, height: auto, margin: 12mm)
#set text(size: 11pt)
#let vertices = (
  (id: "i", role: "incoming", label: $e^-$, label-offset: (-0.4, 0)),
  (id: "j", role: "incoming", label: $e^+$, label-offset: (-0.4, 0)),
  (id: "o", role: "outgoing", label: $e^-$, label-offset: (0.4, 0)),
  (id: "k", role: "outgoing", label: $e^+$, label-offset: (0.4, 0)),
  (id: "a"), (id: "b"),
)
#let diagrams = (
  (channel: "s", formula: $q_s = p_1 + p_2 = p_3 + p_4 quad s = q_s^2$,
    layout: (main-lines: (("a", "b"),), incoming-order: ("i", "j"), outgoing-order: ("o", "k")),
    edges: (
      ("i", "a", (particle: "fermion", momentum: (label: $p_1$, side: "left"))),
      ("j", "a", (particle: "fermion", arrow: "backward", momentum: (label: $p_2$, side: "right"))),
      ("b", "o", (particle: "fermion", momentum: (label: $p_3$, side: "left"))),
      ("b", "k", (particle: "fermion", arrow: "backward", momentum: (label: $p_4$, side: "right"))),
      ("a", "b", (particle: "photon", momentum: (label: $q_s$, side: "left", offset: 0.35))),
    )),
  (channel: "t", formula: $q_t = p_1 - p_3 = p_4 - p_2 quad t = q_t^2$,
    layout: (main-lines: (("i", "a", "o"), ("j", "b", "k")), incoming-order: ("i", "j"), outgoing-order: ("o", "k")),
    edges: (
      ("i", "a", (particle: "fermion", momentum: (label: $p_1$, side: "left"))),
      ("a", "o", (particle: "fermion", momentum: (label: $p_3$, side: "left"))),
      ("j", "b", (particle: "fermion", arrow: "backward", momentum: (label: $p_2$, side: "right"))),
      ("b", "k", (particle: "fermion", arrow: "backward", momentum: (label: $p_4$, side: "right"))),
      ("a", "b", (particle: "photon", momentum: (label: $q_t$, side: "left", offset: 0.35))),
    )),
)
#for (index, diagram) in diagrams.enumerate() {
  if index > 0 { pagebreak() }
  align(center)[
    *Bhabha scattering: #diagram.channel channel*

    $e^-(p_1) + e^+(p_2) -> e^-(p_3) + e^+(p_4)$

    LEFT: incoming #h(12mm) RIGHT: outgoing

    #block(inset: (top: 5mm, bottom: 5mm), cetz.canvas(length: 12mm, {
      feynman(vertices: vertices, edges: diagram.edges, layout: diagram.layout)
    }))

    #diagram.formula

    Arrows on fermion lines indicate fermion flow.
    Separate labeled arrows indicate momentum.
    For positrons these directions are opposite.
  ]
}
