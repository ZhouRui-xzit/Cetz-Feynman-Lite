// Scalar edges follow charge flow; photon endpoint order is immaterial.
#let photon = (particle: "photon")
#let case(name, loops, connections, incoming: ("i",), outgoing: ("o",)) = (name: name, loops: loops, connections: connections, incoming: incoming, outgoing: outgoing)
#let cases = (
  case("Tree / seagull", 0, (
    ("i", "a"), ("a", "o"), ("g1", "a", photon), ("a", "g2", photon),
  ), incoming: ("i", "g1"), outgoing: ("o", "g2")),
  case("Tree / scalar exchange", 0, (
    ("i", "a"), ("a", "b"), ("b", "o"), ("g1", "a", photon), ("b", "g2", photon),
  ), incoming: ("i", "g1"), outgoing: ("o", "g2")),
  case("Tree / photon exchange", 0, (
    ("i1", "a"), ("a", "i2"), ("o1", "b"), ("b", "o2"), ("a", "b", photon),
  ), incoming: ("i1", "i2"), outgoing: ("o1", "o2")),
  case("1-loop / scalar self-energy", 1, (
    ("i", "a"), ("a", "b"), ("b", "o"), ("a", "b", photon),
  )),
  case("1-loop / photon polarization", 1, (
    ("i", "a", photon), ("a", "b"), ("b", "a"), ("b", "o", photon),
  )),
  case("1-loop / photon tadpole", 1, (
    ("i", "a"), ("a", "o"), ("a", "a", photon),
  )),
  case("1-loop / scalar tadpole", 1, (
    ("i", "a", photon), ("a", "o", photon), ("a", "a"),
  )),
  case("1-loop / vertex triangle", 1, (
    ("i", "a"), ("a", "b"), ("b", "c"), ("c", "o"),
    ("a", "c", photon), ("b", "g", photon),
  ), outgoing: ("o", "g")),
  case("1-loop / four-photon scalar box", 1, (
    ("a", "b"), ("b", "c"), ("c", "d"), ("d", "a"),
    ("i1", "a", photon), ("i2", "b", photon), ("c", "o1", photon), ("d", "o2", photon),
  ), incoming: ("i1", "i2"), outgoing: ("o1", "o2")),
  case("2-loop / scalar sunset", 2, (
    ("i", "a"), ("a", "b", (bend: 0)), ("b", "o"),
    ("a", "b", (particle: "photon", bend: 1)), ("a", "b", (particle: "photon", bend: -1)),
  )),
  case("2-loop / photon sunset", 2, (
    ("i", "a", photon), ("a", "b", (bend: 1)), ("b", "a", (bend: -1)),
    ("a", "b", (particle: "photon", bend: 0)), ("b", "o", photon),
  )),
  case("2-loop / nested scalar self-energy", 2, (
    ("i", "a"), ("a", "b"), ("b", "c"), ("c", "d"), ("d", "o"),
    ("a", "d", photon), ("b", "c", photon),
  )),
  case("2-loop / cubic vacuum", 2, (
    ("a", "b", (bend: 1)), ("b", "a", (bend: -1)), ("a", "b", (particle: "photon", bend: 0)),
  ), incoming: (), outgoing: ()),
  case("2-loop / seagull vacuum", 2, (
    ("a", "a"), ("a", "a", photon),
  ), incoming: (), outgoing: ()),
)

