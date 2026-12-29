#import "@preview/cetz:0.5.3"
#import "../lib.typ": feynman
#import "data/qed-cases.typ": cases
#import "data/qed-constrained.typ": constrained
#import "compton-u.typ" as compton
#set page(width: 180mm, height: auto, margin: 12mm)
#set text(size: 10pt)
#for (i, case) in constrained.enumerate() {
  if i > 0 { pagebreak() }
  [= #case.name
  *Automatic topology layout*
  ]
  align(center, cetz.canvas(length: 8mm, {
    feynman(edges: cases.at(i).edges, incoming: case.incoming, outgoing: case.outgoing)
  }))
  [
  *Main lines + external order + bridge levels*
  ]
  if i == 1 { [LEFT: incoming #h(15mm) RIGHT: outgoing] }
  align(center, cetz.canvas(length: 8mm, {
    if i == 1 {
      feynman(vertices: compton.vertices, edges: compton.edges, layout: case.layout, crossing-gap: 0.12)
    } else {
    feynman(edges: case.edges, incoming: case.incoming, outgoing: case.outgoing, layout: case.layout, crossing-gap: 0.12)
    }
  }))
  if i == 1 { [$q = p_1 - p_4 = p_3 - p_2 quad u = q^2$] }
  [
  #raw(repr(case.layout), lang: "typst")

  #for e in case.edges.filter(e => "route" in e) {
    block(raw(e.id + ": route: " + repr(e.route), lang: "typst"))
  }

  #case.loops loop(s). No vertex coordinates. Arrows indicate fermion flow.
  ]
}
