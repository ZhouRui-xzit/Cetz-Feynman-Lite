// typst compile examples/penguin-auto.typ output/penguin-auto.pdf --root .
// Same contribution as penguin.typ, with no vertex positions, control points,
// bends or layout constraints. Label/momentum offsets only affect annotations.
#import "@preview/cetz:0.5.2"
#import "../lib.typ": feynman
#set page(width: auto, height: auto, margin: 10mm)
#set text(size: 11pt)

#cetz.canvas(length: 14mm, {
  feynman(
    ("in", "a", (particle: "fermion", momentum: (label: $p$,))),
    ("a", "c", (particle: "fermion", label: $t$, label-offset: 0.28)),
    ("c", "b", (particle: "fermion", label: $t$, label-offset: 0.28)),
    ("a", "b", (particle: "photon", label: $W^-$, label-offset: -0.3)),
    ("b", "out", (particle: "fermion", momentum: (label: $p'$,))),
    ("c", "gamma", (particle: "photon", momentum: (label: $k$,))),
    vertices: (
      (id: "in", role: "incoming", label: $b$, label-offset: (-0.3, 0)),
      (id: "a"),
      (id: "c"),
      (id: "b"),
      (id: "out", role: "outgoing", label: $s$, label-offset: (0.3, 0)),
      (id: "gamma", role: "outgoing", label: $gamma$, label-offset: (0.3, 0)),
    ),
  )
})
