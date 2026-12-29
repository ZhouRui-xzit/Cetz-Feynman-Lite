// typst compile examples/qcd-processes.typ output/qcd-processes.pdf --root .
#import "@preview/cetz:0.5.3"
#import "../lib.typ": feynman
#import "data/qcd-cases.typ": cases
#set page(width: 220mm, height: auto, margin: 12mm)
#set text(size: 11pt)
#for (index, case) in cases.enumerate() {
  if index > 0 { pagebreak() }
  [= #case.name: #case.topology
  #case.loops loop(s) · Layout constraints, no vertex coordinates
  ]
  let ids = case.edges.map(e => (e.from, e.to)).flatten().dedup()
  let vertices = ids.map(id => {
    let role = if case.incoming.contains(id) {"incoming"} else if case.outgoing.contains(id) {"outgoing"} else {"interaction"}
    (id: id, role: role, label: case.labels.at(id, default: none),
      label-offset: if role == "incoming" {(-0.65, 0)} else {(0.65, 0)})
  })
  align(center, block(inset: (top: 8mm, bottom: 8mm), cetz.canvas(length: 10mm, {
    feynman(vertices: vertices, edges: case.edges,
      layout: (..case.layout, incoming-order: case.incoming, outgoing-order: case.outgoing))
  })))
  [#case.note

  Incoming: left, #$p_1, p_2$. Outgoing: right, #$p_3, p_4$.
  Each page shows one contribution, not a complete amplitude at that loop order.
  Color factors, loop integrals and counterterms are omitted.
  ]
}
