#import "qed-cases.typ": cases
#let lines = (
  (("i", "a", "b", "o"),),
  (("i", "a", "b", "o"),),
  (("i", "a", "o"), ("j", "b", "k")),
  (("i", "a", "b", "o"),),
  (("i", "a", "b", "o"),),
  (("i", "a", "b", "c", "o"),),
  (("i", "a", "b", "o"), ("j", "d", "c", "k")),
  (("i", "a", "b", "c", "d", "o"),),
  (("i", "a", "b", "c", "d", "o"),),
  (("i", "a", "d", "o"),),
)
#let bridges = (
  (:), (gin: (side: "below", level: 1), gout: (side: "below", level: 1)), (:), (photon: (side: "above", level: 1)),
  (upper: (side: "above", level: 1), lower: (side: "below", level: 1)),
  (virtual: (side: "below", level: 2)), (:),
  (outer: (side: "above", level: 2), inner: (side: "above", level: 1)),
  (g1: (side: "above", level: 2), g2: (side: "above", level: 2)),
  (upper: (side: "above", level: 1), lower: (side: "below", level: 1)),
)
#let constrained = cases.enumerate().map(((i, case)) => (
  ..case,
  layout: (main-lines: lines.at(i), incoming-order: case.incoming,
    outgoing-order: if i == 5 {("k", "o")} else {case.outgoing}),
  edges: case.edges.map(e => if e.id in bridges.at(i) {(..e, route: bridges.at(i).at(e.id))} else {e}),
))
