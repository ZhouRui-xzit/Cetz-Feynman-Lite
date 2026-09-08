#import "@preview/cetz:0.5.2"
#import "feynman.typ": feynman
#import "stress-cases.typ": cases
#set page(width: 190mm, height: 250mm, margin: 12mm)
#set text(size: 10pt)
#for page-index in range(3) {
  if page-index > 0 { pagebreak() }
  text(size: 20pt, weight: "bold")[Scalar QED / stress tests]
  v(3mm)
  [Crossings without dots are not interaction vertices.]
  v(6mm)
  for c in cases.slice(page-index * 3, page-index * 3 + 3) {
    block(breakable: false)[
      #text(weight: "bold", c.name)
      #v(2mm)
      #align(center, cetz.canvas(length: 7mm, {
        feynman(..c.connections, incoming: c.incoming, outgoing: c.outgoing, theory: "scalar-qed")
      }))
    ]
    v(5mm)
  }
}
