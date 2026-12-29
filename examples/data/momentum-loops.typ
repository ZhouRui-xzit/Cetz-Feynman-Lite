// Each list names the chords left out of a spanning tree. The arrow on
// each selected edge defines the positive direction of that loop variable.
#import "multiloop.typ": topology
#let chords = (
  E3: ("e3", "e4"), E4: ("e2", "e4"),
  G2: ("e4", "e6"), G3: ("e2", "e4"), G4: ("e2", "e4"),
  G5: ("e4", "e5", "e6"), G6: ("e5", "e6", "e7", "e8"),
  S1: ("e2", "e4"), S2: ("e0", "e1", "e3"), S3: ("e0", "e1", "e2", "e5"),
  B1: ("e1", "e2"), B2: ("e1", "e2"),
)
#let with-momenta(c, gap: auto) = {
  let args = topology(c)
  let ids = chords.at(c.id, default: range(c.loops).map(i => "bridge" + str(i)))
  let tags = ($k_1$, $k_2$, $k_3$, $k_4$)
  let edges = args.edges.map(e => {
    if e.id not in ids { return e }
    let i = ids.position(id => id == e.id)
    let right = (c.id in ("G1", "G2") and i == 1) or (c.id in ("G4", "S1", "S2") and i == 0)
    let offset = if e.particle == "gluon" {0.34} else {0.25}
    (..e, momentum: (label: tags.at(i), side: if right {"right"} else {"left"},
      label-offset: gap, offset: offset, span: if c.id == "E5" {0.16} else {0.24}))
  })
  (..args, edges: edges)
}

// Leave room between adjacent nested bridges for ten-point math labels.
#let momentum-unit(c) = (E1: 8.7mm, E6: 8mm, Y1: 8.4mm, S3: 14mm).at(c.id, default: c.unit)
