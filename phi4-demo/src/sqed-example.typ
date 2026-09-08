#import "@preview/cetz:0.5.2"
#import "feynman.typ": feynman
#set page(width: auto, height: auto, margin: 10mm)

// One-loop scalar self-energy. Unmarked edges are charged scalars.
#cetz.canvas(length: 9mm, {
  feynman(
    ("i", "a"),
    ("a", "b"),
    ("a", "b", (particle: "photon")),
    ("b", "o"),
    incoming: ("i",), outgoing: ("o",),
    theory: "scalar-qed",
  )
})
