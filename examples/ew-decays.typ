// typst compile examples/ew-decays.typ output/ew-decays.pdf --root .
#import "@preview/cetz:0.5.3"
#import "../lib.typ": feynman
#import "data/ew-cases.typ": cases, vertices
#set page(width: 210mm, height: auto, margin: 12mm)
#set text(size: 11pt)
#for (i, case) in cases.enumerate() {
  if i > 0 { pagebreak() }
  [= #case.title
  #case.subtitle · #case.loops loop(s)
  ]
  align(center, block(inset: (top: 8mm, bottom: 8mm), cetz.canvas(length: 13mm, {
    feynman(vertices: vertices(case), edges: case.edges,
      layout: (..case.at("layout", default: (:)), incoming-order: case.incoming, outgoing-order: case.outgoing))
  })))
  [#case.note

  Incoming parent: left, #$p$. Outgoing decay products: right, #$p_i$.
  Solid arrows indicate fermion flow, not momentum. W and Z use labeled wavy lines.
  These are diagram examples; no amplitude or decay width is evaluated.
  ]
}
