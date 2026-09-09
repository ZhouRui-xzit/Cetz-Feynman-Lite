#import "@preview/cetz:0.5.2"
#import "../../lib.typ": feynman

#cetz.canvas(length: 10mm, {
  feynman(
    ("i", "v", (particle: "fermion")),
    ("v", "o", (particle: "fermion")),
    ("v", "g", (particle: "photon")),
    incoming: ("i",),
    outgoing: ("o", "g"),
  )
})
