// typst compile examples/qed-loops.typ output/qed-loops.pdf --root .
// typst compile examples/qed-loops.typ output/qed-loops-{p}.png --format png --ppi 130 --root .
#import "@preview/cetz:0.5.3"
#import "../lib.typ": feynman
#import "data/qed-cases.typ": cases
#set page(width: 180mm, height: auto, margin: 12mm)
#set text(size: 11pt)
#for (index, case) in cases.enumerate() {
  if index > 0 { pagebreak() }
  [= #case.name
    #case.loops loop(s) · automatic vertex placement and routing
  ]
  let ids = case.edges.map(e => (e.from, e.to)).flatten().dedup()
  let vertices = ids.map(id => {
    let role = if case.incoming.contains(id) {"incoming"} else if case.outgoing.contains(id) {"outgoing"} else {"interaction"}
    (id: id, role: role, label: if role == "interaction" {none} else {text(id)},
      label-offset: if role == "incoming" {(-0.35, 0)} else {(0.35, 0)})
  })
  align(center, block(inset: (top: 8mm, bottom: 8mm), cetz.canvas(length: 10mm, {
    feynman(vertices: vertices, edges: case.edges)
  })))
  [Solid arrows: fermion flow. Wavy lines: photons.

  A crossing without a dot is not an interaction. External IDs identify legs;
  no momentum routing or amplitude is implied. Each page is one contribution,
  not the full amplitude at that order.]
}
