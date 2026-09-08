#import "@preview/cetz:0.5.2"
#import "../lib.typ": feynman
#set page(width: auto, height: auto, margin: 8mm)
#cetz.canvas(length: 10mm, {
  import cetz.draw: *
  feynman(
    ("i", "v", (particle: "fermion", momentum: (label: $p$,))),
    ("v", "o", (particle: "fermion", momentum: (label: $p'$,))),
    ("v", "g", (particle: "photon", momentum: (label: $k$, side: "right"))),
    vertices: (
      (id: "i", at: (-2, 0), marker: "none", label: $e^-$, label-offset: (-0.3, 0)),
      (id: "v", at: (0, 0)),
      (id: "o", at: (2, 1), marker: "none", label: $e^-$, label-offset: (0.3, 0)),
      (id: "g", at: (2, -1), marker: "none", label: $gamma$, label-offset: (0.3, 0)),
    ),
  )
})
