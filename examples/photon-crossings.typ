#import "@preview/cetz:0.5.3"
#import "../lib.typ": feynman
#import "data/qed-cases.typ": cases
#set page(width: 170mm, height: auto, margin: 10mm, fill: if sys.inputs.at("transparent", default: "false") == "true" {none} else {white})
#set text(size: 11pt)
#let case = cases.at(8)
#let diagram(gap, unit: 6.2mm) = cetz.canvas(length: unit, {
  feynman(edges: case.edges, incoming: case.incoming, outgoing: case.outgoing, crossing-gap: gap)
})
= Photon crossings: remove geometry
#grid(columns: (1fr, 1fr), gutter: 8mm,
  [*Original* #parbreak() #diagram(0)],
  [*Gap: 0.12* #parbreak() #diagram(0.12)],
)

The lower wave is split; the upper wave remains continuous.
Wave phase is preserved. No background-colored mask is drawn.

#block(fill: rgb("e2f1eb"), width: 100%, inset: 6mm)[
  *Same drawing on a colored background*
  #align(center, diagram(0.12, unit: 9mm))
]

Edge IDs determine the crossing order. Compile with
`--input transparent=true` to export a transparent page.
