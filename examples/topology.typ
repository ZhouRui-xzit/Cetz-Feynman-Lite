#import "../lib.typ": diagram-data, render
#set page(width: 170mm, height: auto, margin: 12mm)
#set text(size: 10pt)
= Topology-aware lightweight layout
Triangle with local external legs:
#render(diagram-data(("a", "b", (particle: "fermion")), ("b", "c", (particle: "fermion")),
  ("c", "a", (particle: "fermion")), ("i1", "a", (particle: "photon")),
  ("i2", "a", (particle: "photon")), ("c", "o", (particle: "photon")),
  incoming: ("i1", "i2"), outgoing: ("o",)))

Box:
#render(diagram-data(("a", "b"), ("b", "c"), ("c", "d"), ("d", "a"),
  ("i", "a"), ("c", "o"), incoming: ("i",), outgoing: ("o",)))

Chain ordered by connectivity (a, z, b, c):
#render(diagram-data(("a", "z"), ("z", "b"), ("b", "c")))

Fixed collinear vertices; automatic edge bypass:
#render(diagram-data(vertices: (
  (id: "a", at: (0, 0), label: $a$), (id: "b", at: (2, 0), label: $b$, label-offset: (0, -0.3)), (id: "c", at: (4, 0), label: $c$)),
  edges: (("a", "b"), ("b", "c"), ("a", "c"))))

Bubble and tadpole:
#render(diagram-data(("i", "a"), ("a", "b"), ("a", "b"), ("b", "b"), ("b", "o"),
  incoming: ("i",), outgoing: ("o",)))

Manual bend 0.3 (blue) with an automatic parallel edge:
#render(diagram-data(vertices: ((id: "a", at: (0, 0)), (id: "b", at: (4, 0))), edges: (
  ("a", "b", (id: "a", bend: 0.3, particle: "fermion", style: (paint: blue))),
  ("a", "b", (id: "b", particle: "fermion")),
)))
