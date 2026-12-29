// typst compile examples/gluons.typ output/gluons.pdf --root .
// typst compile examples/gluons.typ output/gluons-{p}.png --format png --ppi 140 --root .
#import "@preview/cetz:0.5.3"
#import "../lib.typ": feynman
#import "data/gluon-cases.typ": cases
#set page(width: 170mm, height: auto, margin: 12mm)
#set text(size: 11pt)
#for (index, case) in cases.enumerate() {
  if index > 0 { pagebreak() }
  [= #case.name
  #case.loops loop(s) · No explicit vertex coordinates
  ]
  let ids = case.edges.map(e => (e.from, e.to)).flatten().dedup()
  let vertices = ids.map(id => {
    let role = if case.incoming.contains(id) {"incoming"} else if case.outgoing.contains(id) {"outgoing"} else {"interaction"}
    (id: id, role: role, label: if role == "interaction" {none} else {$g$},
      label-offset: if role == "incoming" {(-0.4, 0)} else {(0.4, 0)})
  })
  align(center, block(inset: (top: 8mm, bottom: 8mm), cetz.canvas(length: 12mm, {
    feynman(vertices: vertices, edges: case.edges,
      layout: (..case.at("layout", default: (:)), incoming-order: case.incoming, outgoing-order: case.outgoing))
  })))
  [#case.note

  Coils: gluons. Left external legs are incoming; right external legs are outgoing.
  Color indices, momentum labels and amplitude factors are omitted.
  ]
}
