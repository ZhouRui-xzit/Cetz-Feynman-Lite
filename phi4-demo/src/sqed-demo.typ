#import "@preview/cetz:0.5.2"
#import "feynman.typ": feynman
#import "sqed-cases.typ": cases
#set page(width: 190mm, height: 260mm, margin: 12mm)
#set text(size: 10pt)
#for level in (0, 1, 2) {
  if level > 0 { pagebreak() }
  text(size: 20pt, weight: "bold")[Scalar QED / #(level)-loop]
  v(3mm)
  [Arrows: scalar charge flow. Waves: photons. Topology and rendering checks.]
  v(7mm)
  grid(columns: (1fr, 1fr), column-gutter: 7mm, row-gutter: 10mm,
    ..cases.filter(c => c.loops == level).map(c => block(breakable: false)[
      #text(weight: "bold", c.name)
      #v(4mm)
      #align(center, cetz.canvas(length: 7mm, {
        feynman(..c.connections, incoming: c.incoming, outgoing: c.outgoing, theory: "scalar-qed")
      }))
    ])
  )
}

