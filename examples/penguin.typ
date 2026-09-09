// typst compile examples/penguin.typ output/penguin.pdf --root .
// Representative b -> s gamma contribution, photon emitted from the top line.
// Reference: https://ep-news.web.cern.ch/you-have-love-penguins
#import "@preview/cetz:0.5.2"
#import "../lib.typ": feynman
#set page(width: auto, height: auto, margin: 10mm)
#set text(size: 11pt)

#cetz.canvas(length: 14mm, {
  import cetz.draw: *
  feynman(
    ("in", "a", (particle: "fermion", momentum: (label: $p$,))),
    ("a", "c", (particle: "fermion", label: $t$,
      controls: ((-1.2, 0.8), (-0.6, 1.4)), label-offset: 0.28)),
    ("c", "b", (particle: "fermion", label: $t$,
      controls: ((0.6, 1.4), (1.2, 0.8)), label-offset: 0.28)),
    ("a", "b", (particle: "photon", label: $W^-$,
      controls: ((-1.2, -1.5), (1.2, -1.5)), label-offset: -0.3)),
    ("b", "out", (particle: "fermion", momentum: (label: $p'$,))),
    ("c", "gamma", (particle: "photon", momentum: (label: $k$,))),
    vertices: (
      (id: "in", role: "incoming", at: (-3.3, 0), label: $b$, label-offset: (-0.3, 0)),
      (id: "a", at: (-1.2, 0)),
      (id: "c", at: (0, 1.4)),
      (id: "b", at: (1.2, 0)),
      (id: "out", role: "outgoing", at: (3.3, 0), label: $s$, label-offset: (0.3, 0)),
      (id: "gamma", role: "outgoing", at: (2.5, 2.7), label: $gamma$, label-offset: (0.3, 0)),
    ),
  )
  content((0, -2), $b -> s gamma$)
})
